#!/bin/bash
set -e

# Instalar Docker (a AWS CLI já vem no Amazon Linux 2023)
dnf install -y docker
systemctl start docker
systemctl enable docker

# Login no Amazon ECR (credenciais do LabInstanceProfile)
ECR_REGISTRY=$(echo "${docker_image}" | cut -d'/' -f1)
aws ecr get-login-password --region ${aws_region} \
  | docker login --username AWS --password-stdin "$${ECR_REGISTRY}"

# Pull e run do serviço
docker pull ${docker_image}
docker run -d \
  --name technova-notifications \
  --restart unless-stopped \
  -p ${service_port}:${service_port} \
  -e NODE_ENV=production \
  -e PORT=${service_port} \
  ${docker_image}
