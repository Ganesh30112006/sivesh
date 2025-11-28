#!/bin/bash

echo "=========================================="
echo "Deploying Expense Tracker to Kubernetes"
echo "=========================================="

# Create namespace
echo "Creating namespace..."
kubectl apply -f k8s/namespace.yaml

# Deploy MySQL
echo "Deploying MySQL database..."
kubectl apply -f k8s/mysql-deployment.yaml

# Wait for MySQL to be ready
echo "Waiting for MySQL to be ready..."
kubectl wait --for=condition=ready pod -l app=mysql -n expense-tracker --timeout=300s

# Deploy Backend
echo "Deploying backend service..."
kubectl apply -f k8s/backend-deployment.yaml

# Wait for Backend to be ready
echo "Waiting for backend to be ready..."
kubectl wait --for=condition=ready pod -l app=backend -n expense-tracker --timeout=300s

# Deploy Frontend
echo "Deploying frontend service..."
kubectl apply -f k8s/frontend-deployment.yaml

# Deploy HPA
echo "Deploying Horizontal Pod Autoscaler..."
kubectl apply -f k8s/hpa.yaml

# Show status
echo ""
echo "=========================================="
echo "Deployment Status"
echo "=========================================="
kubectl get pods -n expense-tracker
echo ""
kubectl get svc -n expense-tracker
echo ""
kubectl get hpa -n expense-tracker

echo ""
echo "=========================================="
echo "Deployment Complete!"
echo "=========================================="
echo ""
echo "Access the application:"
echo "  - Port Forward: kubectl port-forward -n expense-tracker svc/frontend 3000:80"
echo "  - Then open: http://localhost:3000"
echo ""
echo "Or for NodePort access:"
echo "  kubectl get svc frontend -n expense-tracker"
echo "  Access via: http://<node-ip>:<node-port>"
echo ""
