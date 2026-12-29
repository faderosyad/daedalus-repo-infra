output "workspace" {
  description = "Active Terraform workspace."
  value       = local.environment
}

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.main.name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = aws_eks_cluster.main.arn
}

output "cluster_endpoint" {
  description = "Endpoint URL for the EKS Kubernetes API server."
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_version" {
  description = "Kubernetes control plane version of the EKS cluster."
  value       = aws_eks_cluster.main.version
}

output "cluster_security_group_id" {
  description = "Primary cluster security group ID created by Amazon EKS."
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the EKS cluster."
  value       = aws_eks_cluster.main.certificate_authority[0].data
  sensitive   = true
}

output "oidc_provider_arn" {
  description = "ARN of the IAM OIDC provider for IRSA."
  value       = aws_iam_openid_connect_provider.main.arn
}

output "oidc_provider_url" {
  description = "Issuer URL of the IAM OIDC provider for IRSA."
  value       = aws_iam_openid_connect_provider.main.url
}

output "node_group_arn" {
  description = "ARN of the EKS managed node group."
  value       = aws_eks_node_group.main.arn
}

output "node_group_status" {
  description = "Status of the EKS managed node group."
  value       = aws_eks_node_group.main.status
}

output "ebs_csi_role_arn" {
  description = "ARN of the IAM role used by the EBS CSI Driver via EKS Pod Identity."
  value       = aws_iam_role.ebs_csi.arn
}

output "configure_kubectl_command" {
  description = "AWS CLI command to configure kubectl for this cluster."
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${aws_eks_cluster.main.name}"
}
