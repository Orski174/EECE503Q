# 🚀 LAB8 Quick Start

## Files Fixed
- ✅ `terraform.tfvars` - SSH from anywhere (0.0.0.0/0)
- ✅ `userdata/manager-init.sh` - Fixed YAML tabs→spaces, added network, better logging
- ✅ `userdata/worker-join.sh` - Added progress logging
- ✅ `userdata/docker-install.sh` - Added verification steps

## Deploy in 3 Commands

```bash
# 1. Deploy infrastructure
cd terraform-swarm
terraform apply -auto-approve

# 2. Wait 10 minutes, then check status
./check-bootstrap.sh

# 3. SSH to manager and verify
ssh -i ~/.ssh/id_ed25519 ec2-user@$(terraform output -raw swarm_manager_ip)
docker node ls
docker service ls
```

## Key Commands

### Check Bootstrap Logs
```bash
# Manager
ssh ec2-user@$MANAGER_IP sudo tail -f /var/log/swarm-manager-init.log

# Worker
ssh ec2-user@$WORKER_IP sudo tail -f /var/log/swarm-worker-join.log
```

### Manual Recovery
```bash
# If swarm didn't initialize
docker swarm init --advertise-addr $(hostname -I | awk '{print $1}')

# Get join token
docker swarm join-token worker

# On worker, join manually
docker swarm join --token SWMTKN-... MANAGER_IP:2377
```

### Test Services
```bash
# Health check
curl http://$MANAGER_IP:3000/api/health

# Get items
curl http://$MANAGER_IP:3000/api/items

# Test routing mesh (works from any node)
curl http://$WORKER1_IP:3000/api/health
curl http://$WORKER2_IP:3000/api/health
```

### Scale & Update
```bash
# Scale API to 5 replicas
docker service scale myapp_api=5

# Rolling update (change image tag)
docker service update --image YOUR_ECR_URL:v2 myapp_api --with-registry-auth
```

## Troubleshooting

**Problem: Nothing is happening after terraform apply**
- Wait 5-10 minutes for userdata scripts
- Run `./check-bootstrap.sh` to see SSM parameters
- Check logs on manager: `sudo tail -f /var/log/swarm-manager-init.log`

**Problem: Workers not joining**
- Check security group allows ports 2377, 7946, 4789
- Verify SSM parameters exist: `aws ssm get-parameters-by-path --path /lab8/swarm --recursive`
- Check worker logs: `sudo tail -f /var/log/swarm-worker-join.log`

**Problem: Services not starting**
- Check ECR login: `docker login` on nodes
- View service logs: `docker service logs myapp_api`
- Check service state: `docker service ps myapp_api --no-trunc`

See `DEPLOYMENT_GUIDE.md` for detailed troubleshooting.
