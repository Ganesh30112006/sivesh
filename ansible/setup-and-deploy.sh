#!/bin/bash

# Expense Tracker - Ansible Deployment Script for Ubuntu
# This script sets up Ansible and deploys the application

set -e

echo "=========================================="
echo "Expense Tracker - Ansible Setup & Deploy"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check if running on Ubuntu/WSL
if ! grep -qi ubuntu /etc/os-release 2>/dev/null; then
    print_warning "This script is designed for Ubuntu. Continuing anyway..."
fi

# Update package list
print_info "Updating package list..."
sudo apt update

# Install Ansible if not already installed
if ! command -v ansible &> /dev/null; then
    print_info "Installing Ansible..."
    sudo apt install -y ansible
else
    print_info "Ansible is already installed: $(ansible --version | head -n1)"
fi

# Install Python and pip
print_info "Ensuring Python and pip are installed..."
sudo apt install -y python3 python3-pip

# Install required Python packages
print_info "Installing Python dependencies..."
pip3 install --user kubernetes openshift PyYAML

# Install Ansible Kubernetes collection
print_info "Installing Ansible Kubernetes collection..."
ansible-galaxy collection install kubernetes.core --force

# Install kubectl if not already installed
if ! command -v kubectl &> /dev/null; then
    print_info "Installing kubectl..."
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
    rm kubectl
else
    print_info "kubectl is already installed: $(kubectl version --client --short 2>/dev/null || kubectl version --client)"
fi

# Check kubectl connectivity
print_info "Checking Kubernetes cluster connectivity..."
if kubectl cluster-info &> /dev/null; then
    print_info "Successfully connected to Kubernetes cluster"
    kubectl cluster-info
else
    print_error "Cannot connect to Kubernetes cluster"
    print_info "Please configure kubectl with: kubectl config view"
    exit 1
fi

# Navigate to ansible directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd "$SCRIPT_DIR"

# Run syntax check
print_info "Checking playbook syntax..."
if ansible-playbook deploy.yml --syntax-check; then
    print_info "Syntax check passed"
else
    print_error "Syntax check failed"
    exit 1
fi

# Ask user if they want to deploy
echo ""
read -p "Do you want to deploy the application now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Starting deployment..."
    echo ""
    
    # Run the deployment playbook
    ansible-playbook deploy.yml -v
    
    echo ""
    print_info "=========================================="
    print_info "Deployment Complete!"
    print_info "=========================================="
    print_info "Frontend: http://localhost:30081"
    print_info "Backend: http://localhost:30082/expense-tracker-api"
    print_info "=========================================="
else
    print_info "Deployment cancelled. You can deploy later with:"
    print_info "  ansible-playbook deploy.yml"
fi

echo ""
print_info "To undeploy the application, run:"
print_info "  ansible-playbook undeploy.yml"
