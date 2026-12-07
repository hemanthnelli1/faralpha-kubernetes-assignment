$ErrorActionPreference = "Stop"

Write-Host "`n=== Kubernetes Nodes ===" -ForegroundColor Cyan
kubectl get nodes

Write-Host "`n=== Running Pods ===" -ForegroundColor Cyan
kubectl get pods -o wide

Write-Host "`n=== Deployments ===" -ForegroundColor Cyan
kubectl get deployments

Write-Host "`n=== StatefulSets ===" -ForegroundColor Cyan
kubectl get statefulsets

Write-Host "`n=== Services ===" -ForegroundColor Cyan
kubectl get services

Write-Host "`n=== Persistent Storage ===" -ForegroundColor Cyan
kubectl get pv,pvc

Write-Host "`n=== Horizontal Pod Autoscaler ===" -ForegroundColor Cyan
kubectl get hpa

Write-Host "`n=== Pod Resource Usage ===" -ForegroundColor Cyan
kubectl top pods

Write-Host "`n=== Verification Output Complete ===" -ForegroundColor Green