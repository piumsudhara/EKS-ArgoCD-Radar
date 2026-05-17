# ── Radar Namespace ───────────────────────────────────────────────────────────

resource "kubernetes_namespace" "radar" {
  metadata {
    name = "radar"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  depends_on = [module.eks]
}

# ── Radar Helm Release ────────────────────────────────────────────────────────

resource "helm_release" "radar" {
  name             = "radar"
  repository       = "https://skyhook-io.github.io/helm-charts"
  chart            = "radar"
  namespace        = kubernetes_namespace.radar.metadata[0].name
  create_namespace = false

  wait            = true
  timeout         = 300
  cleanup_on_fail = true

  # Expose via LoadBalancer for easy POC access
  set {
    name  = "service.type"
    value = "LoadBalancer"
  }

  # Enable pod logs viewer
  set {
    name  = "rbac.podLogs"
    value = "true"
  }

  # Enable pod exec (terminal in UI)
  set {
    name  = "rbac.podExec"
    value = "true"
  }

  # Enable port forwarding
  set {
    name  = "rbac.portForward"
    value = "true"
  }

  depends_on = [
    kubernetes_namespace.radar,
    helm_release.argocd # ensures ArgoCD CRDs exist before Radar starts
  ]
}
