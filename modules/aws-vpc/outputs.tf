output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "subnet_id" {
  description = "Subnet ID"
  value       = aws_subnet.this.id
}

output "main_route_table_id" {
  description = "Main route table ID of the VPC"
  value       = aws_vpc.this.main_route_table_id
}
