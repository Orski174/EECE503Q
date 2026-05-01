# LAB8 Manual Swarm Setup

## 1. Deploy Infrastructure

```bash
cd terraform-swarm
terraform apply -auto-approve
```

Wait 2-3 minutes for instances to boot and Docker to install.

## 2. Get Instance IPs

```bash
terraform output
```

Save the IPs:
- Manager Public IP
- Worker 1 Public IP  
- Worker 2 Public IP
- Manager Private IP (for swarm init)

## 3. Initialize Swarm on Manager

```bash
# SSH to manager
ssh -i ~/.ssh/id_ed25519 ec2-user@<MANAGER_PUBLIC_IP>

# Wait for Docker to be ready (check log)
sudo tail -f /var/log/docker-install.log
# Wait until you see "Docker install completed"

# Initialize swarm
docker swarm init --advertise-addr <MANAGER_PRIVATE_IP>

# Get worker join token
docker swarm join-token worker
# Copy the full "docker swarm join --token ..." command
```

## 4. Join Workers to Swarm

```bash
# SSH to worker 1
ssh -i ~/.ssh/id_ed25519 ec2-user@<WORKER1_PUBLIC_IP>

# Wait for Docker
sudo tail -f /var/log/docker-install.log

# Paste the join command from step 3
docker swarm join --token SWMTKN-... <MANAGER_PRIVATE_IP>:2377

# Repeat for worker 2
ssh -i ~/.ssh/id_ed25519 ec2-user@<WORKER2_PUBLIC_IP>
docker swarm join --token SWMTKN-... <MANAGER_PRIVATE_IP>:2377
```

## 5. Verify Swarm (on Manager)

```bash
docker node ls
# Should show 3 nodes: 1 Leader + 2 Workers
```

## 6. Login to ECR (on all nodes)

```bash
# On manager
aws ecr get-login-password --region eu-north-1 | \
  docker login --username AWS --password-stdin \
  647731194663.dkr.ecr.eu-north-1.amazonaws.com

# Repeat on worker 1 and worker 2
```

## 7. Deploy Stack (on Manager)

```bash
# Create stack file
mkdir -p /opt/lab8
cat > /opt/lab8/docker-compose.swarm.yml << 'EOFSTACK'
version: '3.8'

networks:
  app-network:
    driver: overlay

services:
  api:
    image: 647731194663.dkr.ecr.eu-north-1.amazonaws.com/lab8-docker-app:v1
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

# Deploy the stack
docker stack deploy -c /opt/lab8/docker-compose.swarm.yml myapp --with-registry-auth

# Check services
docker service ls
docker service ps myapp_api
docker service ps myapp_db
```

## 8. Test the API

```bash
# From manager
curl http://localhost:3000/api/health
curl http://localhost:3000/api/items

# Test routing mesh (from any node)
curl http://<WORKER1_PRIVATE_IP>:3000/api/health
curl http://<WORKER2_PRIVATE_IP>:3000/api/health
```

## 9. Scale Services

```bash
# Scale API to 5 replicas
docker service scale myapp_api=5

# Check scaling
docker service ps myapp_api
```

## 10. Rolling Update

```bash
# Update to v2 (if you build and push v2)
docker service update --image 647731194663.dkr.ecr.eu-north-1.amazonaws.com/lab8-docker-app:v2 \
  myapp_api --with-registry-auth

# Watch the update
watch docker service ps myapp_api
```

## 11. Deploy Challenge App

```bash
# Create challenge stack
mkdir -p /opt/challenge
cat > /opt/challenge/docker-compose.yml << 'EOFCHALLENGE'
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
EOFCHALLENGE

# Deploy
docker stack deploy -c /opt/challenge/docker-compose.yml challenge

# Check
docker service ls
docker service ps challenge_challenge

# Test
curl http://localhost:8080
```

## Quick Commands Reference

```bash
# Check swarm status
docker node ls

# List services
docker service ls

# Scale a service
docker service scale <service>=<replicas>

# View service logs
docker service logs <service>

# View service details
docker service ps <service> --no-trunc

# Remove a stack
docker stack rm <stack-name>

# Update service image
docker service update --image <new-image> <service> --with-registry-auth
```

## Cleanup

```bash
# On manager, remove stacks
docker stack rm myapp
docker stack rm challenge

# On your local machine
cd terraform-swarm
terraform destroy -auto-approve
```
