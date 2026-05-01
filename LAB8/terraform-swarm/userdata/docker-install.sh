#!/bin/bash
# User data script to install Docker on Amazon Linux 2023

set -euo pipefail

exec > >(tee -a /var/log/docker-install.log | logger -t docker-install -s 2>/dev/console) 2>&1

echo "=== Docker install started at $(date -Iseconds) ==="

# Update system
echo "Updating system packages..."
yum update -y

# Install Docker
echo "Installing Docker..."
yum install -y docker

# Start and enable Docker
echo "Starting Docker service..."
systemctl start docker
systemctl enable docker

# Verify Docker is running
echo "Verifying Docker installation..."
if ! docker info >/dev/null 2>&1; then
	echo "ERROR: Docker failed to start"
	exit 1
fi

# Add ec2-user to docker group
usermod -aG docker ec2-user

# Install Docker Compose
echo "Installing Docker Compose..."
DOCKER_COMPOSE_VERSION="2.24.5"
curl -L "https://github.com/docker/compose/releases/download/v${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Install git, AWS CLI and other useful tools
echo "Installing additional tools..."
yum install -y git jq awscli tmux

# Configure Docker daemon
echo "Configuring Docker daemon..."
cat > /etc/docker/daemon.json <<'EOFDOCKER'
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "live-restore": true
}
EOFDOCKER

# Restart Docker to apply configuration
echo "Restarting Docker to apply configuration..."
systemctl restart docker

# Wait for Docker to be ready after restart
for i in {1..30}; do
	if docker info >/dev/null 2>&1; then
		echo "Docker is ready after configuration"
		break
	fi
	echo "Waiting for Docker to restart... attempt $i/30"
	sleep 2
done

# Verify Docker version
docker --version
docker compose version

# Create a marker file
echo "Docker installation completed at $(date -Iseconds)" > /var/log/docker-install.done
echo "=== Docker install completed at $(date -Iseconds) ==="
