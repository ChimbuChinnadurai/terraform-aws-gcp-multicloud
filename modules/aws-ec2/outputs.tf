output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Private IP address of the instance"
  value       = aws_instance.this.private_ip
}

output "eice_id" {
  description = "EC2 Instance Connect Endpoint ID"
  value       = aws_ec2_instance_connect_endpoint.this.id
}

output "instance_security_group_id" {
  description = "Security group ID attached to the instance"
  value       = aws_security_group.instance.id
}

output "private_key_pem" {
  description = "PEM-encoded private key for SSH access (sensitive)"
  value       = tls_private_key.this.private_key_pem
  sensitive   = true
}
