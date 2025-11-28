# Expense Tracker - Kubernetes Deployment
# PowerShell script for Windows

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Deploying Expense Tracker to Kubernetes" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# Create namespace
Write-Host "`nCreating namespace..." -ForegroundColor Yellow
kubectl apply -f k8s/namespace.yaml

# Deploy MySQL
Write-Host "`nDeploying MySQL database..." -ForegroundColor Yellow
kubectl apply -f k8s/mysql-deployment.yaml

# Wait for MySQL to be ready
Write-Host "`nWaiting for MySQL to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=mysql -n expense-tracker --timeout=300s

# Deploy Backend
Write-Host "`nDeploying backend service..." -ForegroundColor Yellow
kubectl apply -f k8s/backend-deployment.yaml

# Wait for Backend to be ready
Write-Host "`nWaiting for backend to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=backend -n expense-tracker --timeout=300s

# Deploy Frontend
Write-Host "`nDeploying frontend service..." -ForegroundColor Yellow
kubectl apply -f k8s/frontend-deployment.yaml

# Deploy HPA
Write-Host "`nDeploying Horizontal Pod Autoscaler..." -ForegroundColor Yellow
kubectl apply -f k8s/hpa.yaml

# Show status
Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "Deployment Status" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
kubectl get pods -n expense-tracker
Write-Host ""
kubectl get svc -n expense-tracker
Write-Host ""
kubectl get hpa -n expense-tracker

Write-Host "`n==========================================" -ForegroundColor Green
Write-Host "Deployment Complete!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host "`nAccess the application:" -ForegroundColor Yellow
Write-Host "  - Port Forward: kubectl port-forward -n expense-tracker svc/frontend 3000:80" -ForegroundColor White
Write-Host "  - Then open: http://localhost:3000" -ForegroundColor White
Write-Host "`nOr for NodePort access:" -ForegroundColor Yellow
Write-Host "  kubectl get svc frontend -n expense-tracker" -ForegroundColor White
Write-Host "  Access via: http://<node-ip>:<node-port>" -ForegroundColor White
Write-Host ""
