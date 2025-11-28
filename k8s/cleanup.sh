#!/bin/bash

echo "=========================================="
echo "Cleaning up Expense Tracker from Kubernetes"
echo "=========================================="

echo "Deleting all resources..."
kubectl delete namespace expense-tracker

echo ""
echo "Cleanup complete!"
