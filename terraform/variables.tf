variable "aws_region" {
  description = "AWS region to deploy resources in."
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS profile to use for authentication."
  type        = string
  default     = "alahkar37-user"
}

variable "key_pair_name" {
  description = "AWS key pair to use for EC2 instances."
  type        = string
  default     = "ecommerce-terraform-docker"
}

variable "instance_type" {
  description = "The type of EC2 instance to launch."
  type        = string
  default     = "c7i-flex.large"
}

variable "ssh_ingress_cidr" {
  description = "The CIDR block to allow SSH access from."
  type        = string
  default     = "49.37.108.39/32"
}

variable "docker_image_repository" {
  description = "The Docker image repository to use for the application."
  type        = string
  default     = "amarjyotilahkar/ecommerce-terraform-docker"
}