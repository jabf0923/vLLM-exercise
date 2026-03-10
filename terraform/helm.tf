resource "helm_release" "ingress_nginx" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  namespace        = "ingress-nginx"
  create_namespace = true

  depends_on = [aws_eks_node_group.main]
}

resource "helm_release" "vllm" {
  name    = "vllm"
  chart   = "${path.module}/../helm/vllm"
  timeout = 900

  # ...existing code...
  depends_on = [
    aws_eks_node_group.main
  ]
}

resource "helm_release" "fastapi_app" {
  name  = "qa-service"
  chart = "${path.module}/../helm/fastapi-app"

  set {
    name  = "image.repository"
    value = aws_ecr_repository.fastapi.repository_url
  }

  depends_on = [
    helm_release.ingress_nginx,
    helm_release.vllm,
    null_resource.docker_build_push,
  ]
}
