# EKS Cluster + ArgoCD (POC) — v2

Terraform code to provision a dev/POC EKS cluster with ArgoCD pre-installed.

## What's Fixed in v2
- Kubernetes/Helm providers use `exec` with `aws eks get-token` instead of
  static token — this avoids token expiry and Unauthorized errors
- `helm_release` timeout increased to 600s
- `cleanup_on_fail = true` added so failed installs don't leave dirty state
- ArgoCD data source lookups removed from outputs (caused plan-time failures)
- EKS module bumped to `~> 20.31` (fixes resolve_conflicts deprecation warning)

## Prerequisites
- AWS CLI v2 configured (`aws configure`)
- Terraform >= 1.5
- kubectl
- helm (optional — Terraform handles install)

## Usage

### 1. Initialize
```bash
terraform init
```

### 2. Preview
```bash
terraform plan
```

### 3. Deploy (~15 mins)
```bash
terraform apply --auto-approve
```

### 4. Configure kubectl
```bash
aws eks update-kubeconfig --name poc-eks-cluster --region us-east-1
```

### 5. Verify nodes
```bash
kubectl get nodes
```

### 6. Get ArgoCD URL (wait ~2 mins for LoadBalancer)
```bash
kubectl get svc argocd-server -n argocd \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

### 7. Get ArgoCD admin password
```bash
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d
```

Open `http://<url-from-step-6>` and login with `admin` + password from step 7.

### 8. Get Radar URL (wait ~2 mins for LoadBalancer)
```bash
kubectl get svc radar -n radar \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

Open `http://<url-from-step-8>` — no login required for POC.

## Files

| File | Description |
|------|-------------|
| `main.tf` | Providers, VPC, EKS cluster |
| `argocd.tf` | ArgoCD namespace + Helm release |
| `radar.tf` | Radar namespace + Helm release |
| `variables.tf` | All input variables |
| `outputs.tf` | Cluster info + kubectl commands |
| `terraform.tfvars` | Your values |

## Cleanup
```bash
terraform destroy --auto-approve
```
