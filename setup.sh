#!/bin/bash

set -e

echo "Setting up Kubeflow Pipelines with MinIO on Kind..."

# Check if kind is installed
if ! command -v kind &> /dev/null; then
    echo "Kind is not installed. Please install it first:"
    echo "curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64"
    echo "chmod +x ./kind && sudo mv ./kind /usr/local/bin/kind"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "kubectl is not installed. Please install it first."
    exit 1
fi

# Create Kind cluster
echo "Creating Kind cluster..."
kind create cluster --config=kind-config.yaml

# Wait for cluster to be ready
echo "Waiting for cluster to be ready..."
kubectl wait --for=condition=Ready nodes --all --timeout=300s

echo "Kind cluster created successfully!"
echo "Cluster info:"
kubectl cluster-info --context kind-kubeflow