# ── ArgoCD Namespace ─────────────────────────────────────────────────────────

resource "kubernetes_namespace" "argocd" {
  metadata {
    name = "argocd"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  # Wait for node group to be fully ready before creating namespace
  depends_on = [
    module.eks
  ]
}

# ── ArgoCD Helm Release ───────────────────────────────────────────────────────

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  namespace        = kubernetes_namespace.argocd.metadata[0].name
  create_namespace = false # namespace managed above

  wait            = true
  timeout         = 600  # 10 mins — enough for slow node starts
  cleanup_on_fail = true # clean up if install fails

  # ── Server ──────────────────────────────────────────────────────────────
  set {
    name  = "server.service.type"
    value = "LoadBalancer"
  }

  # Disable TLS on argocd-server (terminate at LB)
  set {
    name  = "server.extraArgs[0]"
    value = "--insecure"
  }

  # ── Resource limits (right-sized for t3.medium POC nodes) ───────────────
  set {
    name  = "server.resources.requests.cpu"
    value = "100m"
  }
  set {
    name  = "server.resources.requests.memory"
    value = "128Mi"
  }
  set {
    name  = "server.resources.limits.cpu"
    value = "500m"
  }
  set {
    name  = "server.resources.limits.memory"
    value = "512Mi"
  }

  # ── Redis ────────────────────────────────────────────────────────────────
  set {
    name  = "redis.resources.requests.cpu"
    value = "100m"
  }
  set {
    name  = "redis.resources.requests.memory"
    value = "64Mi"
  }

  # ── Repo server ──────────────────────────────────────────────────────────
  set {
    name  = "repoServer.resources.requests.cpu"
    value = "100m"
  }
  set {
    name  = "repoServer.resources.requests.memory"
    value = "128Mi"
  }

  depends_on = [
    kubernetes_namespace.argocd
  ]
}
