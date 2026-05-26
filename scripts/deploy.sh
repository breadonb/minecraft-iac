#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-us-west-2}"

terraform -chdir=terraform init -input=false
terraform -chdir=terraform apply -input=false -auto-approve -target=aws_ecr_repository.minecraft

REPO=$(terraform -chdir=terraform output -raw ecr_repository_url)
REGISTRY="${REPO%/*}"

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker build -t "$REPO:latest" docker
docker push "$REPO:latest"

terraform -chdir=terraform apply -input=false -auto-approve
