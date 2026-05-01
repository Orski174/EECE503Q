set -euo pipefail

exec > >(tee -a /var/log/swarm-worker-join.log | logger -t swarm-worker-join -s 2>/dev/console) 2>&1

AWS_REGION="${aws_region}"
ECR_REGION="${ecr_region}"
APP_IMAGE="${app_image}"
SSM_PREFIX="${swarm_ssm_prefix}"

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
	-H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
	http://169.254.169.254/latest/meta-data/instance-id)
STATUS_PARAM="$SSM_PREFIX/bootstrap/$INSTANCE_ID"

set_status() {
	local status="$1"
	local stage="$2"

	aws ssm put-parameter \
		--region "$AWS_REGION" \
		--name "$STATUS_PARAM" \
		--type String \
		--value "role=worker;status=$status;stage=$stage;time=$(date -Iseconds)" \
		--overwrite >/dev/null
}

on_error() {
	local line="$1"
	local code="$2"
	set_status "error" "line-$line-exit-$code" || true
	echo "Worker bootstrap failed at line $line with exit code $code"
}

trap 'on_error "$LINENO" "$?"' ERR

echo "=== Worker bootstrap started at $(date -Iseconds) ==="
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

echo "Logging into ECR registry"
REGISTRY=$(echo "$APP_IMAGE" | cut -d/ -f1)
aws ecr get-login-password --region "$ECR_REGION" | docker login --username AWS --password-stdin "$REGISTRY" || true
set_status "running" "ecr-login-attempted"

echo "Waiting for manager token and IP from SSM"
MANAGER_PRIVATE_IP=""
WORKER_TOKEN=""

for i in {1..120}; do
	echo "Attempt $i/120 to retrieve swarm join metadata..."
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
		echo "Successfully retrieved manager IP and worker token"
		break
	fi
	sleep 10
done

if [ -z "$MANAGER_PRIVATE_IP" ] || [ -z "$WORKER_TOKEN" ]; then
	set_status "error" "missing-join-metadata"
	echo "Failed to retrieve swarm join metadata from SSM"
	exit 1
fi

echo "Joining Swarm manager at $MANAGER_PRIVATE_IP:2377"
if [ "$(docker info --format '{{.Swarm.LocalNodeState}}' 2>/dev/null || true)" != "active" ]; then
	docker swarm join --token "$WORKER_TOKEN" "$MANAGER_PRIVATE_IP:2377"
fi

set_status "success" "joined-swarm"
echo "=== Worker bootstrap completed at $(date -Iseconds) ==="
