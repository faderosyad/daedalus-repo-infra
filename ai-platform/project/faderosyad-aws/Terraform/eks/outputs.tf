output "workspace" {
  description = "Active Terraform workspace."
  value       = local.environment
}

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = module.eks.cluster_arn
}

output "cluster_endpoint" {
  description = "Endpoint URL for the EKS Kubernetes API server."
  value       = module.eks.cluster_endpoint
}

output "cluster_version" {
  description = "Kubernetes control plane version of the EKS cluster."
  value       = module.eks.cluster_version
}

output "cluster_security_group_id" {
  description = "Primary cluster security group ID created by Amazon EKS."
  value       = module.eks.cluster_security_group_id
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for the EKS cluster."
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "oidc_provider_arn" {
  description = "ARN of the IAM OIDC provider for IRSA."
  value       = module.eks.oidc_provider_arn
}

output "oidc_provider_url" {
  description = "Issuer URL of the IAM OIDC provider for IRSA."
  value       = module.eks.cluster_oidc_issuer_url
}

output "node_group_arn" {
  description = "ARN of the EKS managed node group."
  value       = module.eks.eks_managed_node_groups["main"].node_group_arn
}

output "node_group_status" {
  description = "Status of the EKS managed node group."
  value       = module.eks.eks_managed_node_groups["main"].node_group_status
}

output "ebs_csi_role_arn" {
  description = "ARN of the IAM role used by the EBS CSI Driver via EKS Pod Identity."
  value       = module.ebs_csi_pod_identity.iam_role_arn
}

output "configure_kubectl_command" {
  description = "AWS CLI command to configure kubectl for this cluster."
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}
