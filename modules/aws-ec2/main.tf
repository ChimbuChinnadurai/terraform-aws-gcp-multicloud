# ─── SSH Key Pair ─────────────────────────────────────────────────────────────
# Generates a temporary RSA key pair and uploads the public key to AWS.
# Retrieve the private key after apply:
#   terraform output -raw aws_test_instance_private_key > /tmp/aws-test.pem
#   chmod 600 /tmp/aws-test.pem

resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "this" {
  key_name   = var.instance_name
  public_key = tls_private_key.this.public_key_openssh

  tags = { Name = var.instance_name }
}

# ─── Amazon Linux 2023 AMI ───────────────────────────────────────────────────
# AL2023 ships with ec2-instance-connect pre-installed and uses 'ec2-user'.

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ─── Security Group: EC2 Instance Connect Endpoint ───────────────────────────
# EICE requires outbound port 22 into the VPC to proxy the SSH tunnel.

resource "aws_security_group" "eice" {
  name        = "${var.instance_name}-eice-sg"
  description = "Allows EICE to forward SSH into the VPC"
  vpc_id      = var.vpc_id

  egress {
    description = "SSH to instances in VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = { Name = "${var.instance_name}-eice-sg" }
}

# ─── EC2 Instance Connect Endpoint ───────────────────────────────────────────
# Enables `aws ec2-instance-connect ssh` to private-IP instances with no
# bastion or VPN required from the operator's machine.
#
# preserve_client_ip = true  →  the instance's AuthorizedKeysCommand sees the
# real client IP when looking up the pushed public key in IMDS. With false the
# instance sees the EICE's VPC IP and the key lookup always misses → Permission
# denied. IAM on the EICE is the security boundary; the SG allows SSH broadly.

resource "aws_ec2_instance_connect_endpoint" "this" {
  subnet_id          = var.subnet_id
  security_group_ids = [aws_security_group.eice.id]
  preserve_client_ip = true

  tags = { Name = "${var.instance_name}-eice" }
}

# ─── Security Group: EC2 Instance ────────────────────────────────────────────

resource "aws_security_group" "instance" {
  name        = "${var.instance_name}-sg"
  description = "nginx test instance"
  vpc_id      = var.vpc_id

  # With preserve_client_ip = true the instance sees the real client IP, so
  # the SG must allow SSH from any address. Access control is enforced by IAM
  # (ec2-instance-connect:OpenTunnel on the EICE resource).
  ingress {
    description = "SSH via EC2 Instance Connect Endpoint (IAM-controlled)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP from GCP VPCs and VPC-internal traffic (for connectivity tests)
  ingress {
    description = "HTTP from allowed CIDRs (GCP + VPC)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = concat([var.vpc_cidr], var.allowed_ingress_cidrs)
  }

  # ICMP (ping) from GCP VPCs and VPC-internal
  ingress {
    description = "ICMP from allowed CIDRs (GCP + VPC)"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = concat([var.vpc_cidr], var.allowed_ingress_cidrs)
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.instance_name}-sg" }
}

# ─── EC2 Instance ─────────────────────────────────────────────────────────────

resource "aws_instance" "this" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.instance.id]
  associate_public_ip_address = false # private IP only
  key_name                    = aws_key_pair.this.key_name

  user_data = <<-EOT
    #!/bin/bash
    dnf install -y nginx
    systemctl enable --now nginx
    echo "<h1>nginx on AWS VPC ($(hostname -I | awk '{print $1}'))</h1>" \
      > /usr/share/nginx/html/index.html
  EOT

  user_data_replace_on_change = true

  tags = { Name = var.instance_name }
}
