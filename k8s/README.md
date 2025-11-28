# Expense Tracker - Kubernetes Deployment Guide

## Prerequisites

- Kubernetes cluster (minikube, Docker Desktop, or cloud provider)
- kubectl installed and configured
- Docker images available on Docker Hub (`ganesh301106/expense-tracker-backend:latest` and `ganesh301106/expense-tracker-frontend:latest`)

## Architecture

The application is deployed with the following components:
- **MySQL Database**: Persistent storage for application data
- **Backend Service**: Spring Boot API (2 replicas by default)
- **Frontend Service**: React application served by Nginx (2 replicas by default)
- **Ingress**: Routes external traffic to services
- **HPA**: Auto-scales backend and frontend based on CPU/Memory usage

## Deployment Steps

### 1. Create Namespace
```bash
kubectl apply -f k8s/namespace.yaml
```

### 2. Deploy MySQL Database
```bash
kubectl apply -f k8s/mysql-deployment.yaml
```

Wait for MySQL to be ready:
```bash
kubectl wait --for=condition=ready pod -l app=mysql -n expense-tracker --timeout=300s
```

### 3. Deploy Backend
```bash
kubectl apply -f k8s/backend-deployment.yaml
```

Wait for backend to be ready:
```bash
kubectl wait --for=condition=ready pod -l app=backend -n expense-tracker --timeout=300s
```

### 4. Deploy Frontend
```bash
kubectl apply -f k8s/frontend-deployment.yaml
```

### 5. (Optional) Deploy Ingress
```bash
kubectl apply -f k8s/ingress.yaml
```

Note: Requires Ingress controller (like nginx-ingress) installed in your cluster.

### 6. (Optional) Deploy HPA for Auto-scaling
```bash
kubectl apply -f k8s/hpa.yaml
```

Note: Requires metrics-server installed in your cluster.

## Deploy All at Once
```bash
kubectl apply -f k8s/
```

## Access the Application

### Using LoadBalancer (Cloud Providers)
```bash
kubectl get svc frontend -n expense-tracker
```
Look for the EXTERNAL-IP and access the application.

### Using NodePort (Local/Minikube)
Modify frontend service type to NodePort:
```bash
kubectl patch svc frontend -n expense-tracker -p '{"spec":{"type":"NodePort"}}'
kubectl get svc frontend -n expense-tracker
```

For Minikube:
```bash
minikube service frontend -n expense-tracker
```

### Using Port-Forward (Development)
```bash
kubectl port-forward -n expense-tracker svc/frontend 8080:80
```
Access at: http://localhost:8080

## Verify Deployment

Check all pods are running:
```bash
kubectl get pods -n expense-tracker
```

Check services:
```bash
kubectl get svc -n expense-tracker
```

Check logs:
```bash
# Backend logs
kubectl logs -n expense-tracker -l app=backend -f

# Frontend logs
kubectl logs -n expense-tracker -l app=frontend -f

# MySQL logs
kubectl logs -n expense-tracker -l app=mysql -f
```

## Scaling

### Manual Scaling
```bash
# Scale backend
kubectl scale deployment backend -n expense-tracker --replicas=3

# Scale frontend
kubectl scale deployment frontend -n expense-tracker --replicas=3
```

### Auto-scaling (HPA)
HPA is configured to automatically scale between 2-5 replicas based on CPU/Memory usage.

Check HPA status:
```bash
kubectl get hpa -n expense-tracker
```

## Update Application

### Update Backend
```bash
# Build and push new image
docker build -t ganesh301106/expense-tracker-backend:latest .
docker push ganesh301106/expense-tracker-backend:latest

# Restart deployment
kubectl rollout restart deployment backend -n expense-tracker
```

### Update Frontend
```bash
# Build and push new image
docker build -t ganesh301106/expense-tracker-frontend:latest .
docker push ganesh301106/expense-tracker-frontend:latest

# Restart deployment
kubectl rollout restart deployment frontend -n expense-tracker
```

## Monitor Deployment

Check rollout status:
```bash
kubectl rollout status deployment/backend -n expense-tracker
kubectl rollout status deployment/frontend -n expense-tracker
```

Describe resources:
```bash
kubectl describe deployment backend -n expense-tracker
kubectl describe deployment frontend -n expense-tracker
kubectl describe svc -n expense-tracker
```

## Troubleshooting

### Pod not starting
```bash
kubectl describe pod <pod-name> -n expense-tracker
kubectl logs <pod-name> -n expense-tracker
```

### Service not accessible
```bash
kubectl get endpoints -n expense-tracker
kubectl describe svc frontend -n expense-tracker
```

### Database connection issues
```bash
# Check MySQL is running
kubectl exec -it <mysql-pod-name> -n expense-tracker -- mysql -uroot -proot -e "SHOW DATABASES;"

# Check backend can reach MySQL
kubectl exec -it <backend-pod-name> -n expense-tracker -- curl mysql:3306
```

## Clean Up

Remove all resources:
```bash
kubectl delete namespace expense-tracker
```

Or remove individually:
```bash
kubectl delete -f k8s/
```

## Configuration

### Update Database Credentials
Edit `k8s/mysql-deployment.yaml` and `k8s/backend-deployment.yaml` to change passwords.

### Update Resource Limits
Edit the `resources` section in deployment files to adjust CPU/Memory limits.

### Update Replicas
Change `replicas` value in deployment files or use `kubectl scale`.

## Production Considerations

1. **Secrets Management**: Use external secret management (e.g., HashiCorp Vault, AWS Secrets Manager)
2. **Database**: Consider using managed database service instead of running MySQL in cluster
3. **Persistent Storage**: Configure appropriate storage class for your cloud provider
4. **Ingress**: Configure SSL/TLS certificates for HTTPS
5. **Monitoring**: Deploy Prometheus and Grafana for monitoring
6. **Logging**: Configure centralized logging (ELK stack, Loki, etc.)
7. **Backup**: Set up automated database backups
8. **Network Policies**: Implement network policies for security
9. **Resource Quotas**: Define resource quotas for the namespace
10. **RBAC**: Configure proper role-based access control

## Health Endpoints

- Frontend: `http://<frontend-service>/`
- Backend: `http://<backend-service>:8086/expense-tracker-api/auth/health`

## Environment Variables

### Backend
- `SPRING_PROFILES_ACTIVE`: Active Spring profile (mysql/h2)
- `SPRING_DATASOURCE_URL`: Database connection URL
- `SPRING_DATASOURCE_USERNAME`: Database username
- `SPRING_DATASOURCE_PASSWORD`: Database password

### MySQL
- `MYSQL_ROOT_PASSWORD`: Root password
- `MYSQL_DATABASE`: Database name to create
