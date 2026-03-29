#!/bin/bash
# Script to push Docker image to AWS ECR
# Usage: ./push-to-ecr.sh [version]

set -e

VERSION="${1:-v1}"
REGION="${AWS_REGION:-eu-north-1}"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REPO_NAME="lab8-docker-app"
ECR_URL="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
FULL_IMAGE="${ECR_URL}/${REPO_NAME}:${VERSION}"

echo "=== Building image ==="
cd "$(dirname "$0")/../docker-app"
docker build -t docker-app:${VERSION} .

echo "=== Creating ECR repository (if not exists) ==="
aws ecr describe-repositories --repository-names ${REPO_NAME} --region ${REGION} 2>/dev/null || \
  aws ecr create-repository --repository-name ${REPO_NAME} --region ${REGION} --image-scanning-configuration scanOnPush=true

echo "=== Logging into ECR ==="
aws ecr get-login-password --region ${REGION} | docker login --username AWS --password-stdin ${ECR_URL}

echo "=== Tagging and pushing image ==="
docker tag docker-app:${VERSION} ${FULL_IMAGE}
docker push ${FULL_IMAGE}

echo ""
echo "=== SUCCESS ==="
echo "Image pushed to: ${FULL_IMAGE}"
echo ""
echo "To pull this image on EC2 nodes:"
echo "  aws ecr get-login-password --region ${REGION} | docker login --username AWS --password-stdin ${ECR_URL}"
echo "  docker pull ${FULL_IMAGE}"
