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
