#!/usr/bin/env bash
set -euo pipefail
REGION=$(terraform -chdir=terraform output -raw region)
CLUSTER=$(terraform -chdir=terraform output -raw cluster_name)
SERVICE=$(terraform -chdir=terraform output -raw service_name)
PORT=$(terraform -chdir=terraform output -raw server_port)

aws ecs wait services-stable --cluster "$CLUSTER" --services "$SERVICE" --region "$REGION"
TASK=$(aws ecs list-tasks --cluster "$CLUSTER" --service-name "$SERVICE" --desired-status RUNNING --region "$REGION" --query 'taskArns[0]' --output text)
ENI=$(aws ecs describe-tasks --cluster "$CLUSTER" --tasks "$TASK" --region "$REGION" --query "tasks[0].attachments[0].details[?name=='networkInterfaceId'].value | [0]" --output text)
IP=$(aws ec2 describe-network-interfaces --network-interface-ids "$ENI" --region "$REGION" --query 'NetworkInterfaces[0].Association.PublicIp' --output text)

echo "Server: ${IP}:${PORT}"
nmap -sV -Pn -p "T:${PORT}" "$IP"
