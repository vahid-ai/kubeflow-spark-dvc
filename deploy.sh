#!/bin/bash

set -e

echo "Deploying MinIO and Kubeflow Pipelines..."

# Deploy MinIO
echo "Deploying MinIO..."
kubectl apply -f minio.yaml

# Wait for MinIO to be ready
echo "Waiting for MinIO to be ready..."
kubectl wait --for=condition=Available --timeout=300s deployment/minio -n minio-system

# Create kubeflow namespace
echo "Creating kubeflow namespace..."
kubectl create namespace kubeflow --dry-run=client -o yaml | kubectl apply -f -

# Install Kubeflow Pipelines
echo "Installing Kubeflow Pipelines standalone..."
export PIPELINE_VERSION=2.0.0
kubectl apply -k "github.com/kubeflow/pipelines/manifests/kustomize/env/platform-agnostic?ref=$PIPELINE_VERSION"

# Apply our custom configuration
echo "Applying custom MinIO configuration..."
kubectl apply -f kfp-install.yaml

# Create MinIO bucket for pipelines
echo "Creating MinIO bucket..."
kubectl run minio-mc --rm -it --restart=Never --image=minio/mc \
  --command -- mc alias set myminio http://minio-service.minio-system.svc.cluster.local:9000 minio minio123 \
  || true

kubectl run minio-mc --rm -it --restart=Never --image=minio/mc \
  --command -- mc mb myminio/mlpipeline \
  || true

# Wait for Kubeflow Pipelines to be ready
echo "Waiting for Kubeflow Pipelines to be ready..."
kubectl wait --for=condition=Available --timeout=600s deployment/ml-pipeline -n kubeflow || true

echo "Setup complete!"
echo ""
echo "To access the Kubeflow Pipelines UI:"
echo "kubectl port-forward svc/ml-pipeline-ui 8080:80 -n kubeflow"
echo "Then open http://localhost:8080"
echo ""
echo "To access MinIO console:"
echo "kubectl port-forward svc/minio-service 9001:9001 -n minio-system"
echo "Then open http://localhost:9001 (user: minio, password: minio123)"