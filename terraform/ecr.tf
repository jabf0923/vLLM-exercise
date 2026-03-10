resource "aws_ecr_repository" "fastapi" {
  name         = "fastapi-qa"
  force_delete = true
}




resource "null_resource" "docker_build_push" {
  triggers = {
    app_hash = filemd5("${path.module}/../app/main.py")
    docker_hash = filemd5("${path.module}/../app/Dockerfile")
    requirements_hash = filemd5("${path.module}/../app/requirements.txt")
  }

  provisioner "local-exec" {
    command = <<EOT
      aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.fastapi.repository_url}
      docker build -t ${aws_ecr_repository.fastapi.repository_url}:latest ${path.module}/../app
      docker push ${aws_ecr_repository.fastapi.repository_url}:latest
    EOT
    interpreter = ["bash", "-c"]
  }

  depends_on = [aws_ecr_repository.fastapi]
}
