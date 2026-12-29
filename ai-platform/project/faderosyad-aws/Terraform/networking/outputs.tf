output "vpc_id" {
  description = "ID of the VPC for the active workspace."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "IPv4 CIDR block of the VPC for the active workspace."
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs keyed by availability zone."
  value       = { for az, subnet in aws_subnet.public : az => subnet.id }
}

output "private_subnet_ids" {
  description = "Private subnet IDs keyed by availability zone."
  value       = { for az, subnet in aws_subnet.private : az => subnet.id }
}

output "public_subnet_cidrs" {
  description = "Public subnet CIDRs keyed by availability zone."
  value       = { for az, subnet in aws_subnet.public : az => subnet.cidr_block }
}

output "private_subnet_cidrs" {
  description = "Private subnet CIDRs keyed by availability zone."
  value       = { for az, subnet in aws_subnet.private : az => subnet.cidr_block }
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway for private subnet egress."
  value       = aws_nat_gateway.main.id
}

output "nat_gateway_public_ip" {
  description = "Public IP address allocated to the NAT gateway."
  value       = aws_eip.nat.public_ip
}

output "private_route_table_id" {
  description = "ID of the private route table associated with private subnets."
  value       = aws_route_table.private.id
}
