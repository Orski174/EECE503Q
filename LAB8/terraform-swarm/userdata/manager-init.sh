echo "=== Manager bootstrap started at $(date) ===" | tee -a /var/log/swarm-manager-init.log

AWS_REGION="${aws_region}"
ECR_REGION="${ecr_region}"
APP_IMAGE="${app_image}"
SSM_PREFIX="${swarm_ssm_prefix}"

# Wait for Docker daemon
for i in {1..60}; do
	if docker info >/dev/null 2>&1; then
		break
	fi
	sleep 5
done

# Get manager private IP from IMDSv2
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
	-H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
MANAGER_PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
	http://169.254.169.254/latest/meta-data/local-ipv4)

# Initialize swarm using the required command
if [ "$(docker info --format '{{.Swarm.LocalNodeState}}' 2>/dev/null || true)" != "active" ]; then
	docker swarm init --advertise-addr "$MANAGER_PRIVATE_IP"
fi

# Publish join data to SSM for workers
WORKER_TOKEN=$(docker swarm join-token -q worker)
aws ssm put-parameter \
	--region "$AWS_REGION" \
	--name "$SSM_PREFIX/manager-ip" \
	--type String \
	--value "$MANAGER_PRIVATE_IP" \
	--overwrite

aws ssm put-parameter \
	--region "$AWS_REGION" \
	--name "$SSM_PREFIX/worker-token" \
	--type String \
	--value "$WORKER_TOKEN" \
	--overwrite

# ECR login for stack deployment
REGISTRY=$(echo "$APP_IMAGE" | cut -d/ -f1)
aws ecr get-login-password --region "$ECR_REGION" | docker login --username AWS --password-stdin "$REGISTRY"

# Wait for workers to join before deploying stack
for i in {1..80}; do
	READY_NODES=$(docker node ls --format '{{.Status}}' | grep -c '^Ready$' || true)
	if [ "$READY_NODES" -ge 3 ]; then
		break
	fi
	sleep 10
done

mkdir -p /opt/lab8
cat > /opt/lab8/docker-compose.swarm.yml <<EOF
version: '3.8'
services:
	api:
		image: ${app_image}
		ports:
			- "3000:3000"
		environment:
			DB_HOST: db
			DB_USER: root
			DB_PASS: ***REMOVED***
			DB_NAME: docker_lab
		deploy:
			replicas: 3
			update_config:
				parallelism: 1
				delay: 10s
			restart_policy:
				condition: on-failure

	db:
		image: mysql:8
		environment:
			MYSQL_ROOT_PASSWORD: ***REMOVED***
			MYSQL_DATABASE: docker_lab
		volumes:
			- db_data:/var/lib/mysql
		deploy:
			replicas: 1
			placement:
				constraints:
					- node.role == manager

volumes:
	db_data:
EOF

docker stack deploy -c /opt/lab8/docker-compose.swarm.yml myapp --with-registry-auth
docker service ls >> /var/log/swarm-manager-init.log 2>&1 || true

echo "=== Manager bootstrap completed at $(date) ===" | tee -a /var/log/swarm-manager-init.log
