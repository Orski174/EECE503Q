# LAB8 Swarm Deployment Guide

## ✅ Fixed Issues

### 1. **Terraform tfvars - SSH Access**
- Changed `my_ip = "0.0.0.0/0"` to allow SSH from anywhere

### 2. **Manager Init Script - YAML Formatting**
- **CRITICAL FIX**: The docker-compose.swarm.yml was using TABS instead of SPACES
- Docker Compose YAML requires spaces for indentation (tabs cause parse errors)
- Fixed heredoc delimiter to use single quotes to prevent variable expansion issues
- Added overlay network for proper service-to-service communication
- Added dependency management (API depends on DB)
- Added better error handling and logging

### 3. **Worker Join Script - Better Logging**
- Added progress messages for each SSM retrieval attempt
- Added explicit error messages when Docker daemon fails to start
- Better debugging output to identify where the process hangs

### 4. **Docker Install Script - Verification**
- Added verification that Docker actually started after installation
- Added verification after Docker restart (configuration apply)
- Added `live-restore: true` to Docker daemon config for better reliability
- Removed fish shell (not needed, reduces potential issues)

## 🚀 Deployment Steps

### Step 1: Apply Terraform
```bash
cd /home/orski/projects/EECE503Q/LAB8/terraform-swarm
terraform init
terraform plan
terraform apply -auto-approve
```

### Step 2: Check Bootstrap Status
Wait 5-10 minutes for userdata scripts to complete, then:
```bash
./check-bootstrap.sh
```

This will show:
- All SSM parameters (bootstrap status for each node)
- EC2 instance list with IPs
- Manager IP and SSH commands

### Step 3: Monitor Logs on Manager
```bash
# Get manager IP
MANAGER_IP=$(terraform output -raw swarm_manager_ip)

# SSH to manager
ssh -i ~/.ssh/id_ed25519 ec2-user@$MANAGER_IP

# Check Docker install log
sudo tail -f /var/log/docker-install.log

# Check manager init log
sudo tail -f /var/log/swarm-manager-init.log

# Check if swarm initialized
docker node ls
```

### Step 4: Monitor Logs on Workers
```bash
# Get worker IPs
WORKER1_IP=$(terraform output -raw swarm_worker_1_ip)
WORKER2_IP=$(terraform output -raw swarm_worker_2_ip)

# SSH to worker
ssh -i ~/.ssh/id_ed25519 ec2-user@$WORKER1_IP

# Check Docker install log
sudo tail -f /var/log/docker-install.log

# Check worker join log
sudo tail -f /var/log/swarm-worker-join.log

# Check if joined swarm
docker info | grep -A 5 Swarm
```

## 🔍 Troubleshooting

### Issue: Swarm Not Initializing on Manager

**Check:**
```bash
ssh ec2-user@$MANAGER_IP
sudo grep -i error /var/log/swarm-manager-init.log
docker info | grep -A 5 Swarm
```

**Common causes:**
- Docker daemon not started yet (wait longer or check `/var/log/docker-install.log`)
- Network issues preventing metadata service access
- IAM role not attached properly

**Fix:**
```bash
# Manually initialize if needed
docker swarm init --advertise-addr $(hostname -I | awk '{print $1}')

# Get worker token
docker swarm join-token worker
```

### Issue: Workers Not Joining

**Check:**
```bash
# On manager, check if token was published to SSM
aws ssm get-parameter --region eu-north-1 --name /lab8/swarm/manager-ip
aws ssm get-parameter --region eu-north-1 --name /lab8/swarm/worker-token

# On worker, check logs
ssh ec2-user@$WORKER1_IP
sudo tail -100 /var/log/swarm-worker-join.log
```

**Common causes:**
- Manager hasn't published token yet (worker script retries for 20 minutes)
- Security group not allowing port 2377 (check `terraform-swarm/security.tf`)
- IAM role doesn't have SSM read permissions

**Fix:**
```bash
# On worker, manually join if you have the token
MANAGER_IP="<manager-private-ip>"
TOKEN="<worker-token>"
docker swarm join --token $TOKEN $MANAGER_IP:2377
```

### Issue: Stack Not Deploying

**Check:**
```bash
# On manager
docker service ls
docker service ps myapp_api --no-trunc
docker service ps myapp_db --no-trunc
docker stack ps myapp --no-trunc
```

**Common causes:**
- ECR image not accessible (check ECR login in logs)
- Compose file syntax error (fixed in this update)
- Not enough resources on nodes

**Fix:**
```bash
# Check service logs
docker service logs myapp_api
docker service logs myapp_db

# Manually deploy if needed
cd /opt/lab8
docker stack deploy -c docker-compose.swarm.yml myapp --with-registry-auth
```

### Issue: Timeouts or Hangs

**Key timeouts in scripts:**
- Docker daemon wait: 5 minutes (60 × 5s)
- Worker SSM retrieval: 20 minutes (120 × 10s)
- Manager worker ready check: 13 minutes (80 × 10s)
- Terraform bootstrap wait: 10 minutes (600s, from `terraform.tfvars`)

**If things seem hung:**
1. Check CloudWatch Console → Log Groups → check for any instance logs
2. SSH to instances and check `/var/log/messages` for system errors
3. Check SSM Parameter Store to see which stage each node reached
4. Use `check-bootstrap.sh` to see current status

## 📋 Validation Checklist

After deployment completes:

- [ ] All 3 instances running: `terraform output`
- [ ] Manager initialized: `ssh ec2-user@$MANAGER_IP docker node ls` shows 3 nodes
- [ ] Stack deployed: `docker service ls` shows api and db services
- [ ] API healthy: `curl http://$MANAGER_IP:3000/api/health`
- [ ] Database working: `curl http://$MANAGER_IP:3000/api/items`
- [ ] Routing mesh: `curl http://$WORKER1_IP:3000/api/health` works from any node

## 🎯 Next: Challenge App Deployment

Once the main stack is running:

```bash
# On manager
mkdir -p /opt/challenge
cat > /opt/challenge/docker-compose.yml <<'EOF'
version: '3.8'

services:
  challenge:
    image: orski/ant-server:latest
    ports:
      - "8080:8080"
    deploy:
      replicas: 3
      update_config:
        parallelism: 1
        delay: 10s
      restart_policy:
        condition: on-failure
EOF

docker stack deploy -c /opt/challenge/docker-compose.yml challenge
docker service ls
docker service ps challenge_challenge
```

Test: `curl http://$MANAGER_IP:8080`

## 📸 Screenshot Checklist

1. ✅ Docker Compose locally (`docker-compose ps`)
2. ✅ Browser/curl `/api/health` and `/api/items` (local)
3. ✅ AWS ECR with pushed image and tag
4. ✅ `docker node ls` on manager (3 nodes)
5. ✅ `docker service ls` showing stack services
6. ✅ Curl all 3 node IPs showing different hostnames
7. ✅ `docker service scale myapp_api=5` output
8. ✅ `docker service update` with `--image` flag
9. ✅ Challenge app `docker service ps challenge_challenge`
