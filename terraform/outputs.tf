output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.ecommerce_server.id
}

output "public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = aws_instance.ecommerce_server.public_ip
}

output "public_dns" {
  description = "Public DNS of the EC2 instance"
  value       = aws_instance.ecommerce_server.public_dns
}

output "application_url" {
  description = "Public URL of the E-Commerce application"
  value       = "http://${aws_instance.ecommerce_server.public_dns}"
}

output "ssh_command" {
  description = "SSH command to connect to the EC2 instance"
  value       = "ssh -i ../ecommerce-terraform-docker.pem ubuntu@${aws_instance.ecommerce_server.public_ip}"
}


