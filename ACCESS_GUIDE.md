# Expense Tracker - Application Access Guide

## ✅ Application Successfully Deployed!

### Access URLs

**Frontend Application:**
- URL: http://localhost:30081
- NodePort: 30081
- Service: frontend

**Backend API:**
- URL: http://localhost:30082/expense-tracker-api
- Health Check: http://localhost:30082/expense-tracker-api/auth/health
- NodePort: 30082
- Service: backend

### API Endpoints

Base URL: `http://localhost:30082/expense-tracker-api`

**Authentication:**
- Register: `POST /auth/register`
- Login: `POST /auth/login`
- Health: `GET /auth/health`

**Accounts:**
- List: `GET /accounts`
- Create: `POST /accounts`
- Update: `PUT /accounts/{id}`
- Delete: `DELETE /accounts/{id}`

**Transactions:**
- List: `GET /transactions`
- Create: `POST /transactions`
- Update: `PUT /transactions/{id}`
- Delete: `DELETE /transactions/{id}`

**Categories:**
- List: `GET /categories`
- Create: `POST /categories`
- Update: `PUT /categories/{id}`
- Delete: `DELETE /categories/{id}`

**Budgets:**
- List: `GET /budgets`
- Create: `POST /budgets`
- Update: `PUT /budgets/{id}`
- Delete: `DELETE /budgets/{id}`

**Analytics:**
- Dashboard: `GET /analytics/dashboard?startDate=YYYY-MM-DD&endDate=YYYY-MM-DD`
- Spending Trends: `GET /analytics/spending-trends?startDate=YYYY-MM-DD&endDate=YYYY-MM-DD`

### Kubernetes Resources

**Namespace:** expense-tracker

**Deployments:**
- MySQL: 1 replica
- Backend: 2 replicas (auto-scales 2-5)
- Frontend: 2 replicas (auto-scales 2-5)

**Services:**
- MySQL: ClusterIP (3306)
- Backend: NodePort (8086:30082)
- Frontend: NodePort (80:30081)

### Quick Commands

**View Resources:**
```bash
kubectl get all -n expense-tracker
kubectl get pods -n expense-tracker
kubectl get svc -n expense-tracker
```

**View Logs:**
```bash
# Frontend
kubectl logs -n expense-tracker -l app=frontend -f

# Backend
kubectl logs -n expense-tracker -l app=backend -f

# MySQL
kubectl logs -n expense-tracker -l app=mysql -f
```

**Scale Applications:**
```bash
kubectl scale deployment backend -n expense-tracker --replicas=3
kubectl scale deployment frontend -n expense-tracker --replicas=3
```

**Restart Deployments:**
```bash
kubectl rollout restart deployment backend -n expense-tracker
kubectl rollout restart deployment frontend -n expense-tracker
```

**Delete All Resources:**
```bash
kubectl delete namespace expense-tracker
```

### Testing the Application

**1. Test Frontend:**
```bash
curl http://localhost:30081
```

**2. Test Backend Health:**
```bash
curl http://localhost:30082/expense-tracker-api/auth/health
```

**3. Register a User:**
```bash
curl -X POST http://localhost:30082/expense-tracker-api/auth/register `
  -H "Content-Type: application/json" `
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "firstName": "Test",
    "lastName": "User"
  }'
```

**4. Login:**
```bash
curl -X POST http://localhost:30082/expense-tracker-api/auth/login `
  -H "Content-Type: application/json" `
  -d '{
    "username": "testuser",
    "password": "password123"
  }'
```

### Troubleshooting

**Cannot access on port 30081/30082:**
- Ensure Kubernetes cluster is running: `kubectl cluster-info`
- Check if services are running: `kubectl get svc -n expense-tracker`
- Verify pods are healthy: `kubectl get pods -n expense-tracker`

**Backend connection errors:**
- Check backend logs: `kubectl logs -n expense-tracker -l app=backend`
- Verify MySQL is running: `kubectl get pods -n expense-tracker -l app=mysql`

**Frontend not loading:**
- Check frontend logs: `kubectl logs -n expense-tracker -l app=frontend`
- Verify the service: `kubectl describe svc frontend -n expense-tracker`

### Database Access

**From within cluster:**
```bash
kubectl exec -it <mysql-pod-name> -n expense-tracker -- mysql -uroot -proot expense_tracker
```

**Backup Database:**
```bash
kubectl exec -n expense-tracker <mysql-pod-name> -- mysqldump -uroot -proot expense_tracker > backup.sql
```

**Restore Database:**
```bash
kubectl exec -i -n expense-tracker <mysql-pod-name> -- mysql -uroot -proot expense_tracker < backup.sql
```

---

**Deployment Date:** November 28, 2025
**Kubernetes Cluster:** Docker Desktop
**Frontend Port:** 30081
**Backend Port:** 30082
