# ── Cluster Outputs ──────────────────────────────────────────────────────────

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_version" {
  description = "Kubernetes version"
  value       = module.eks.cluster_version
}

output "account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

# ── Convenience Commands ──────────────────────────────────────────────────────

output "configure_kubectl" {
  description = "Run this to configure kubectl after apply"
  value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.aws_region}"
}

output "get_argocd_url" {
  description = "Run this to get the ArgoCD UI URL (after apply)"
  value       = "kubectl get svc argocd-server -n argocd -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
}

output "get_argocd_password" {
  description = "Run this to get the ArgoCD admin password (after apply)"
  value       = "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
}

# ── Radar Outputs ─────────────────────────────────────────────────────────────

output "get_radar_url" {
  description = "Run this to get the Radar UI URL (after apply)"
  value       = "kubectl get svc radar -n radar -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
}
