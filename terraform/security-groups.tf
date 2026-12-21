resource "aws_security_group" "ecommerce_sg" {
  name        = "ecommerce-security-group"
  description = "Security group for ecommerce application"
  vpc_id      = aws_vpc.ecommerce_vpc.id

  # SSH from my public IP only for admin access
  ingress {
    description = "SSH from administrator IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_ingress_cidr]
  }

  # Allow HTTP traffic from anywhere for the application
  ingress {
    description = "HTTP frontend access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Backend and database access within this security group
  ingress {
    description = "Internal application traffic"
    from_port   = 3001
    to_port     = 3004
    protocol    = "tcp"
    self        = true
  }

  ingress {
    description = "Internal MongoDB traffic"
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    self        = true
  }

  # outbound traffic allowed to anywhere from the instance
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ecommerce-security-group"
  }
}