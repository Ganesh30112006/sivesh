# Ansible Deployment for Expense Tracker

This directory contains Ansible playbooks to deploy the Expense Tracker application to Kubernetes.

## Prerequisites

### On Ubuntu (WSL or Native)

1. **Install Ansible:**
```bash
sudo apt update
sudo apt install -y ansible
```

2. **Install Python dependencies:**
```bash
sudo apt install -y python3-pip
pip3 install kubernetes openshift PyYAML
```

3. **Install Ansible Kubernetes collection:**
```bash
ansible-galaxy collection install kubernetes.core
```

4. **Install kubectl:**
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

5. **Configure kubectl to access your cluster:**
   - If using Docker Desktop Kubernetes on Windows, copy the kubeconfig:
```bash
mkdir -p ~/.kube
cp /mnt/c/Users/<YOUR_USERNAME>/.kube/config ~/.kube/config
```

## Files

- `deploy.yml` - Main deployment playbook
- `undeploy.yml` - Cleanup/undeploy playbook
- `inventory.ini` - Ansible inventory file
- `ansible.cfg` - Ansible configuration

## Usage

### Deploy the Application

```bash
cd /mnt/c/Users/chowd/Downloads/sivesh\ project/ansible
ansible-playbook deploy.yml
```

Or with verbose output:
```bash
ansible-playbook deploy.yml -v
```

### Undeploy the Application

```bash
ansible-playbook undeploy.yml
```

### Check Syntax

```bash
ansible-playbook deploy.yml --syntax-check
```

### Dry Run (Check Mode)

```bash
ansible-playbook deploy.yml --check
```

## What Gets Deployed

1. **Namespace**: expense-tracker
2. **MySQL Database**:
   - Deployment with persistent storage
   - ConfigMap for configuration
   - Secret for passwords
   - ClusterIP Service
3. **Backend API**:
   - Deployment (2 replicas)
   - ConfigMap for Spring configuration
   - Secret for database password
   - NodePort Service (port 30082)
   - Horizontal Pod Autoscaler (2-5 replicas)
4. **Frontend Application**:
   - Deployment (2 replicas)
   - NodePort Service (port 30081)
   - Horizontal Pod Autoscaler (2-5 replicas)

## Access the Application

After deployment:
- **Frontend**: http://localhost:30081
- **Backend API**: http://localhost:30082/expense-tracker-api
- **Health Check**: http://localhost:30082/expense-tracker-api/auth/health

## Troubleshooting

### Check playbook output
```bash
ansible-playbook deploy.yml -v
```

### Verify kubectl connectivity
```bash
kubectl cluster-info
kubectl get nodes
```

### Check deployed resources
```bash
kubectl get all -n expense-tracker
```

### View logs
```bash
kubectl logs -n expense-tracker -l app=backend
kubectl logs -n expense-tracker -l app=frontend
```

### Common Issues

1. **kubectl not found**: Make sure kubectl is installed and in PATH
2. **Connection refused**: Verify kubeconfig is properly set up
3. **Permission denied**: Run with appropriate permissions or use sudo for system operations
4. **Module not found**: Install required Python modules: `pip3 install kubernetes openshift PyYAML`

## Variables

You can override variables by creating a `vars.yml` file or using `-e` flag:

```bash
ansible-playbook deploy.yml -e "namespace=my-namespace"
```

Available variables:
- `namespace`: Kubernetes namespace (default: expense-tracker)
- `docker_username`: Docker Hub username (default: ganesh301106)
- `frontend_image`: Frontend Docker image
- `backend_image`: Backend Docker image
- `mysql_image`: MySQL Docker image

## Advanced Usage

### Deploy to specific namespace
```bash
ansible-playbook deploy.yml -e "namespace=production"
```

### Use different Docker images
```bash
ansible-playbook deploy.yml -e "backend_image=myuser/backend:v2.0"
```

### Skip certain tasks
```bash
ansible-playbook deploy.yml --skip-tags "mysql"
```

## Notes

- The playbook uses the `kubernetes.core` Ansible collection
- All resources are deployed to the specified namespace
- Persistent data is stored in PersistentVolumeClaims
- Auto-scaling is enabled via HPA
- Health checks are configured for all services
