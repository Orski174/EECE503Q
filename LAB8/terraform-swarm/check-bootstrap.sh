#!/bin/bash
# Script to check bootstrap status of swarm nodes

set -euo pipefail

REGION="${1:-eu-north-1}"
SSM_PREFIX="/lab8/swarm"

echo "=== Checking Bootstrap Status ==="
echo "Region: $REGION"
echo "SSM Prefix: $SSM_PREFIX"
echo ""

echo "--- SSM Parameters ---"
aws ssm get-parameters-by-path \
  --region "$REGION" \
  --path "$SSM_PREFIX" \
  --recursive \
  --query 'Parameters[*].[Name,Value]' \
  --output table 2>/dev/null || echo "No parameters found yet"

echo ""
echo "--- EC2 Instances ---"
aws ec2 describe-instances \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=Lab8-*" "Name=instance-state-name,Values=running,pending" \
  --query 'Reservations[*].Instances[*].[Tags[?Key==`Name`].Value|[0],InstanceId,State.Name,PublicIpAddress,PrivateIpAddress]' \
  --output table

echo ""
echo "--- Getting Swarm Manager IP (if available) ---"
MANAGER_IP=$(terraform output -raw swarm_manager_ip 2>/dev/null || echo "")
if [ -n "$MANAGER_IP" ]; then
  echo "Manager IP: $MANAGER_IP"
  echo ""
  echo "To check logs on manager:"
  echo "  ssh -i ~/.ssh/id_ed25519 ec2-user@$MANAGER_IP"
  echo "  sudo tail -f /var/log/swarm-manager-init.log"
  echo ""
  echo "To check Docker swarm status on manager:"
  echo "  ssh -i ~/.ssh/id_ed25519 ec2-user@$MANAGER_IP 'docker node ls'"
else
  echo "Manager IP not available yet (run terraform output swarm_manager_ip)"
fi
