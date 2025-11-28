# Expense Tracker - Kubernetes Cleanup
# PowerShell script for Windows

Write-Host "==========================================" -ForegroundColor Red
Write-Host "Cleaning up Expense Tracker from Kubernetes" -ForegroundColor Red
Write-Host "==========================================" -ForegroundColor Red

Write-Host "`nDeleting all resources..." -ForegroundColor Yellow
kubectl delete namespace expense-tracker

Write-Host "`nCleanup complete!" -ForegroundColor Green
