echo "=== Worker bootstrap started at $(date) ===" | tee -a /var/log/swarm-worker-join.log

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

# ECR login to ensure private image pulls succeed on worker
REGISTRY=$(echo "$APP_IMAGE" | cut -d/ -f1)
aws ecr get-login-password --region "$ECR_REGION" | docker login --username AWS --password-stdin "$REGISTRY" || true

# Wait for manager to publish token and IP
MANAGER_PRIVATE_IP=""
WORKER_TOKEN=""

for i in {1..120}; do
	MANAGER_PRIVATE_IP=$(aws ssm get-parameter \
		--region "$AWS_REGION" \
		--name "$SSM_PREFIX/manager-ip" \
		--query 'Parameter.Value' \
		--output text 2>/dev/null || true)

	WORKER_TOKEN=$(aws ssm get-parameter \
		--region "$AWS_REGION" \
		--name "$SSM_PREFIX/worker-token" \
		--query 'Parameter.Value' \
		--output text 2>/dev/null || true)

	if [ -n "$MANAGER_PRIVATE_IP" ] && [ -n "$WORKER_TOKEN" ]; then
		break
	fi
	sleep 10
done

if [ -z "$MANAGER_PRIVATE_IP" ] || [ -z "$WORKER_TOKEN" ]; then
	echo "Failed to retrieve swarm join metadata from SSM" | tee -a /var/log/swarm-worker-join.log
	exit 1
fi

# Join swarm using the required command
if [ "$(docker info --format '{{.Swarm.LocalNodeState}}' 2>/dev/null || true)" != "active" ]; then
	docker swarm join --token "$WORKER_TOKEN" "$MANAGER_PRIVATE_IP:2377"
fi

echo "=== Worker bootstrap completed at $(date) ===" | tee -a /var/log/swarm-worker-join.log
