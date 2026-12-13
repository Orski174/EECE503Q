# LAB8 - Docker: Containers from Zero to Swarm

## Quick Start

### 1. Local Development (Docker Compose)
```bash
cd docker-app
docker compose up -d
curl http://localhost:3000/api/health
curl http://localhost:3000/api/items
docker compose ps  # Screenshot 1
```

### 2. Push to ECR
```bash
./scripts/push-to-ecr.sh v1
# Screenshot 3: AWS Console ECR repo
```

### 3. Swarm Infrastructure (Terraform)
```bash
cd terraform-ecr && terraform init && terraform apply
cd ../terraform-swarm && terraform init && terraform apply
# Or use: ./terraform-swarm/provision-swarm.sh
```

### 4. Initialize Swarm
```bash
# SSH to Manager
ssh -i ~/.ssh/id_ed25519 ec2-user@<MANAGER_IP>

# Initialize swarm
sudo docker swarm init --advertise-addr <MANAGER_PRIVATE_IP>
# Copy the join command

# SSH to each worker and run the join command
ssh ec2-user@<WORKER_IP>
sudo docker swarm join --token <TOKEN> <MANAGER_PRIVATE_IP>:2377

# Back on manager - verify (Screenshot 4)
sudo docker node ls
```

### 5. Deploy to Swarm
```bash
# On manager - login to ECR on all nodes first
# 123456789012 is AWS's documentation example: replace it with your own account ID
# (aws sts get-caller-identity --query Account --output text), as scripts/push-to-ecr.sh does
aws ecr get-login-password --region eu-north-1 | sudo docker login --username AWS --password-stdin 123456789012.dkr.ecr.eu-north-1.amazonaws.com

# Set ECR URL and deploy
export ECR_URL=123456789012.dkr.ecr.eu-north-1.amazonaws.com
export VERSION=v1
sudo docker stack deploy -c docker-compose.swarm.yml myapp

# Screenshot 5
sudo docker service ls

# Screenshot 6 - Test routing mesh
curl http://<MANAGER_IP>:3000/api/health
curl http://<WORKER1_IP>:3000/api/health
curl http://<WORKER2_IP>:3000/api/health

# Screenshot 7 - Scaling
sudo docker service scale myapp_api=5
sudo docker service ps myapp_api

# Screenshot 8 - Rolling update
./scripts/push-to-ecr.sh v2  # From local machine
sudo docker service update --image $ECR_URL/lab8-docker-app:v2 myapp_api
```

### 6. Challenge App
```bash
# On manager
sudo docker stack deploy -c /path/to/challenge-app/docker-compose.yml challenge
sudo docker service ps challenge_ant-server  # Screenshot 9
```

### 7. Cleanup
```bash
sudo docker stack rm myapp challenge
sudo docker swarm leave --force  # on all nodes
./scripts/cleanup.sh  # or terraform destroy
```

## Files Structure
```
LAB8/
├── docker-app/           # Main app
│   ├── src/server.js
│   ├── Dockerfile
│   ├── docker-compose.yml       # Local dev
│   ├── docker-compose.swarm.yml # Swarm deploy
│   ├── database/init.sql
│   └── .env
├── challenge-app/
│   └── docker-compose.yml       # orski/ant-server
├── terraform-ecr/        # ECR repo
├── terraform-swarm/      # 3 EC2 instances
├── scripts/
│   ├── push-to-ecr.sh
│   └── cleanup.sh
├── screenshots/          # 9 required screenshots
└── report.md             # Evidence checklist
```
