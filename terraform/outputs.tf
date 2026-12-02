
output "ec2_public_ip" {
  description = "EC2 public IP address"
  value       = aws_instance.main.public_ip
}

output "ec2_public_dns" {
  description = "EC2 public DNS"
  value       = aws_instance.main.public_dns
}

output "ssh_command" {
  description = "SSH connection command"
  value       = "ssh -i <path-to-private-key> ubuntu@${aws_instance.main.public_ip}"
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "ecr_repository_urls" {
  description = "ECR repository URLs"
  value = {
    app_one = aws_ecr_repository.app_one.repository_url
    app_two = aws_ecr_repository.app_two.repository_url
  }
}

output "cosign_kms_key_arn" {
  value = aws_kms_key.cosign.arn
}

output "cosign_kms_key_alias" {
  value = aws_kms_alias.cosign.name
}
