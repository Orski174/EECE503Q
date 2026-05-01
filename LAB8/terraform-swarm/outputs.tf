output "manager_public_ip" {
  description = "Public IP of Swarm Manager"
  value       = aws_instance.swarm_manager.public_ip
}

output "manager_private_ip" {
  description = "Private IP of Swarm Manager"
  value       = aws_instance.swarm_manager.private_ip
}

output "worker_1_public_ip" {
  description = "Public IP of Worker 1"
  value       = aws_instance.swarm_worker_1.public_ip
}

output "worker_1_private_ip" {
  description = "Private IP of Worker 1"
  value       = aws_instance.swarm_worker_1.private_ip
}

output "worker_2_public_ip" {
  description = "Public IP of Worker 2"
  value       = aws_instance.swarm_worker_2.public_ip
}

output "worker_2_private_ip" {
  description = "Private IP of Worker 2"
  value       = aws_instance.swarm_worker_2.private_ip
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.swarm.id
}

output "ssh_command_manager" {
  description = "SSH command for manager"
  value       = "ssh -i ~/.ssh/id_ed25519 ec2-user@${aws_instance.swarm_manager.public_ip}"
}

output "ssh_command_worker_1" {
  description = "SSH command for worker 1"
  value       = "ssh -i ~/.ssh/id_ed25519 ec2-user@${aws_instance.swarm_worker_1.public_ip}"
}

output "ssh_command_worker_2" {
  description = "SSH command for worker 2"
  value       = "ssh -i ~/.ssh/id_ed25519 ec2-user@${aws_instance.swarm_worker_2.public_ip}"
}

output "swarm_init_command" {
  description = "Command to initialize swarm on manager"
  value       = "docker swarm init --advertise-addr ${aws_instance.swarm_manager.private_ip}"
}

output "all_ips" {
  description = "All node IPs for quick reference"
  value = {
    manager = {
      public  = aws_instance.swarm_manager.public_ip
      private = aws_instance.swarm_manager.private_ip
    }
    worker_1 = {
      public  = aws_instance.swarm_worker_1.public_ip
      private = aws_instance.swarm_worker_1.private_ip
    }
    worker_2 = {
      public  = aws_instance.swarm_worker_2.public_ip
      private = aws_instance.swarm_worker_2.private_ip
    }
  }
}
