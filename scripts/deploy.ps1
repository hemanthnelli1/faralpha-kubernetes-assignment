$ErrorActionPreference = "Stop"

Set-Location (Join-Path $PSScriptRoot "..")

function Run-Command {
    param([scriptblock]$Command)

    & $Command

    if ($LASTEXITCODE -ne 0) {
        throw "Command failed. Deployment stopped."
    }
}

Write-Host "=== Starting Minikube ===" -ForegroundColor Cyan
Run-Command { minikube start }

Write-Host "=== Enabling Metrics Server ===" -ForegroundColor Cyan
Run-Command { minikube addons enable metrics-server }

Write-Host "=== Building Flask Image ===" -ForegroundColor Cyan
Run-Command { minikube image build -t faralpha-flask:v1 . }

Write-Host "=== Configuring MongoDB Secret ===" -ForegroundColor Cyan

kubectl get secret mongodb-secret -o name 2>$null

if ($LASTEXITCODE -ne 0) {
    $rootPassword = [guid]::NewGuid().ToString("N")
    $appPassword = [guid]::NewGuid().ToString("N")

    $uri = "mongodb://flaskuser:${appPassword}@mongodb:27017/flask_db?authSource=flask_db"

    Run-Command {
        kubectl create secret generic mongodb-secret `
            --from-literal=root-username=admin `
            --from-literal=root-password=$rootPassword `
            --from-literal=app-username=flaskuser `
            --from-literal=app-password=$appPassword `
            --from-literal=mongodb-uri=$uri
    }
} else {
    Write-Host "Existing MongoDB Secret retained."
}

Write-Host "=== Creating Persistent Storage ===" -ForegroundColor Cyan
Run-Command { kubectl apply -f k8s/mongodb-pv.yaml }
Run-Command { kubectl apply -f k8s/mongodb-pvc.yaml }

Write-Host "=== Deploying MongoDB ===" -ForegroundColor Cyan
Run-Command { kubectl apply -f k8s/mongodb-init.yaml }
Run-Command { kubectl apply -f k8s/mongodb-service.yaml }
Run-Command { kubectl apply -f k8s/mongodb-statefulset.yaml }

Run-Command {
    kubectl rollout status statefulset/mongodb --timeout=300s
}

Write-Host "=== Deploying Flask ===" -ForegroundColor Cyan
Run-Command { kubectl apply -f k8s/flask-deployment.yaml }
Run-Command { kubectl apply -f k8s/flask-service.yaml }
Run-Command { kubectl apply -f k8s/flask-hpa.yaml }

Run-Command {
    kubectl rollout status deployment/flask-app --timeout=300s
}

Write-Host "=== Deployment Successful ===" -ForegroundColor Green

kubectl get pods
kubectl get services
kubectl get hpa

Write-Host "`nAccess the application using:"
Write-Host "kubectl port-forward svc/flask-service 8080:5000"