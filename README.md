# Kubeflow Pipelines with MinIO on Kind

This repository contains scripts and configurations to set up Kubeflow Pipelines with MinIO object storage on a local Kind cluster.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/)
- [Kind](https://kind.sigs.k8s.io/docs/user/quick-start/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)

## Quick Start

1. Create the Kind cluster:
```bash
./setup.sh
```

2. Deploy MinIO and Kubeflow Pipelines:
```bash
./deploy.sh
```

3. Access the services:

**Kubeflow Pipelines UI:**
```bash
kubectl port-forward svc/ml-pipeline-ui 8080:80 -n kubeflow
```
Then open http://localhost:8080

**MinIO Console:**
```bash
kubectl port-forward svc/minio-service 9001:9001 -n minio-system
```
Then open http://localhost:9001 (username: `minio`, password: `minio123`)

## Configuration

- **MinIO**: Deployed in `minio-system` namespace with 20Gi storage
- **Kubeflow Pipelines**: Uses MinIO as artifact store and object storage
- **Kind cluster**: 3-node cluster with ingress support

## Files

- `kind-config.yaml`: Kind cluster configuration
- `minio.yaml`: MinIO deployment manifests
- `kfp-install.yaml`: Kubeflow Pipelines configuration for MinIO integration
- `setup.sh`: Script to create Kind cluster
- `deploy.sh`: Script to deploy all components

## Monitoring Setup Status

**Check all pods across namespaces:**
```bash
kubectl get pods -A
```

**Check specific namespaces:**
```bash
# MinIO status
kubectl get pods -n minio-system

# Kubeflow Pipelines status
kubectl get pods -n kubeflow
```

**Check deployments:**
```bash
# MinIO deployment
kubectl get deployment minio -n minio-system

# Kubeflow Pipelines deployments
kubectl get deployments -n kubeflow
```

**Check services:**
```bash
# All services
kubectl get svc -A

# MinIO service
kubectl get svc -n minio-system

# Kubeflow services
kubectl get svc -n kubeflow
```

**Check for any failing pods:**
```bash
kubectl get pods -A --field-selector=status.phase!=Running
```

**View logs if something is failing:**
```bash
# MinIO logs
kubectl logs deployment/minio -n minio-system

# Specific Kubeflow component logs (example)
kubectl logs deployment/ml-pipeline -n kubeflow
```

The setup is complete when all pods show `Running` status and deployments show `READY 1/1`.

## Cleanup

To delete the cluster:
```bash
kind delete cluster --name kubeflow
```