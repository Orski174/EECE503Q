set -euo pipefail

exec > >(tee -a /var/log/swarm-manager-init.log | logger -t swarm-manager-init -s 2>/dev/console) 2>&1

AWS_REGION="${aws_region}"
ECR_REGION="${ecr_region}"
APP_IMAGE="${app_image}"
SSM_PREFIX="${swarm_ssm_prefix}"

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
	-H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
	http://169.254.169.254/latest/meta-data/instance-id)
MANAGER_PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
	http://169.254.169.254/latest/meta-data/local-ipv4)
STATUS_PARAM="$SSM_PREFIX/bootstrap/$INSTANCE_ID"

set_status() {
	local status="$1"
	local stage="$2"

	aws ssm put-parameter \
		--region "$AWS_REGION" \
		--name "$STATUS_PARAM" \
		--type String \
		--value "role=manager;status=$status;stage=$stage;time=$(date -Iseconds)" \
		--overwrite >/dev/null
}

on_error() {
	local line="$1"
	local code="$2"
	set_status "error" "line-$line-exit-$code" || true
	echo "Manager bootstrap failed at line $line with exit code $code"
}

trap 'on_error "$LINENO" "$?"' ERR

echo "=== Manager bootstrap started at $(date -Iseconds) ==="
set_status "running" "start"

echo "Waiting for Docker daemon"
for i in {1..60}; do
	if docker info >/dev/null 2>&1; then
		echo "Docker daemon is ready"
		break
	fi
	echo "Waiting for Docker... attempt $i/60"
	sleep 5
done

if ! docker info >/dev/null 2>&1; then
	echo "ERROR: Docker daemon did not start after 5 minutes"
	set_status "error" "docker-not-ready"
	exit 1
fi

echo "Initializing Swarm on manager private IP: $MANAGER_PRIVATE_IP"
if [ "$(docker info --format '{{.Swarm.LocalNodeState}}' 2>/dev/null || true)" != "active" ]; then
	docker swarm init --advertise-addr "$MANAGER_PRIVATE_IP"
fi
set_status "running" "swarm-initialized"

echo "Publishing manager IP and worker token to SSM"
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
set_status "running" "join-token-published"

echo "Logging into ECR registry"
REGISTRY=$(echo "$APP_IMAGE" | cut -d/ -f1)
aws ecr get-login-password --region "$ECR_REGION" | docker login --username AWS --password-stdin "$REGISTRY"
set_status "running" "ecr-login-ok"

echo "Waiting for workers to join"
for i in {1..80}; do
	READY_NODES=$(docker node ls --format '{{.Status}}' | grep -c '^Ready$' || true)
	echo "Ready nodes: $READY_NODES"
	if [ "$READY_NODES" -ge 3 ]; then
		break
	fi
	sleep 10
done
set_status "running" "workers-ready-check-done"

echo "Writing stack file"
mkdir -p /opt/lab8
cat > /opt/lab8/docker-compose.swarm.yml <<EOFSTACK
version: '3.8'

networks:
  app-network:
    driver: overlay

services:
  api:
    image: $${APP_IMAGE}
    ports:
      - "3000:3000"
    environment:
      DB_HOST: db
      DB_USER: root
      DB_PASS: ***REMOVED***
      DB_NAME: docker_lab
      NODE_ENV: production
    networks:
      - app-network
    deploy:
      replicas: 3
      update_config:
        parallelism: 1
        delay: 10s
        order: start-first
      restart_policy:
        condition: on-failure
        delay: 5s
        max_attempts: 3
    depends_on:
      - db

  db:
    image: mysql:8
    environment:
      MYSQL_ROOT_PASSWORD: ***REMOVED***
      MYSQL_DATABASE: docker_lab
    volumes:
      - db_data:/var/lib/mysql
    networks:
      - app-network
    deploy:
      replicas: 1
      placement:
        constraints:
          - node.role == manager
      restart_policy:
        condition: on-failure

volumes:
  db_data:
EOFSTACK

echo "Deploying stack (waiting for images to pull)"
docker stack deploy -c /opt/lab8/docker-compose.swarm.yml myapp --with-registry-auth
echo "Waiting 30s for services to start..."
sleep 30
docker service ls || true

set_status "success" "stack-deployed"
echo "=== Manager bootstrap completed at $(date -Iseconds) ==="
