#!/bin/bash
set -e

echo "=============================="
echo " AWS EKS SETUP SCRIPT STARTED "
echo "=============================="

REGION="ap-south-1"
CLUSTER_NAME="tendify-cluster"
NODEGROUP_NAME="tendify-nodes"
NODE_TYPE="t3.micro"
NODE_COUNT=2

echo "[STEP 1] Checking AWS CLI..."
aws --version

echo "[STEP 2] Checking AWS identity..."
aws sts get-caller-identity

echo "[STEP 3] Installing eksctl..."

if command -v eksctl >/dev/null 2>&1; then
  echo "eksctl already installed"
else
  curl -LO https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz
  tar -xzf eksctl_Linux_amd64.tar.gz
  sudo mv eksctl /usr/local/bin/
  rm -f eksctl_Linux_amd64.tar.gz
fi

echo "[STEP 4] Verifying eksctl binary..."
ls -l /usr/local/bin/eksctl

echo "[STEP 5] Ensuring executable permission..."
sudo chmod +x /usr/local/bin/eksctl

echo "[STEP 6] Verifying PATH..."
echo $PATH | grep -q "/usr/local/bin" && echo "PATH OK" || echo "WARNING: /usr/local/bin not in PATH"

echo "[STEP 7] Verifying eksctl version..."
eksctl version

echo "[STEP 8] Verifying EKS permissions..."
aws eks describe-cluster-versions --region $REGION

echo "======================================"
echo " Creating EKS Cluster (This takes ~20 min)"
echo "======================================"

eksctl create cluster \
  --name $CLUSTER_NAME \
  --region $REGION \
  --nodegroup-name $NODEGROUP_NAME \
  --node-type $NODE_TYPE \
  --nodes $NODE_COUNT

echo "======================================"
echo " EKS CLUSTER CREATED SUCCESSFULLY "
echo "======================================"

echo "[STEP 9] Verifying cluster..."
kubectl get nodes

echo "=============================="
echo " EKS SETUP SCRIPT COMPLETED "
echo "=============================="
