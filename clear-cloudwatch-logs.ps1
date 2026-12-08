# ==============================================================================
# Helper Script to Clear Terminal Audit Logs in LocalStack CloudWatch
# Usage: .\clear-cloudwatch-logs.ps1
# ==============================================================================

$ErrorActionPreference = "Stop"

$logGroupName = "/aws/eks/audit/terminal-commands"
$logStreamName = "audit-tetragon.audit"

Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host " [CloudWatch Logs] Clearing $logGroupName" -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan

# 1. Check if LocalStack pod is running
$localstackPod = kubectl get pod -n localstack -l app=localstack -o jsonpath="{.items[0].metadata.name}" 2>$null
if (-not $localstackPod) {
    Write-Host "[ERROR] LocalStack pod not found. Please deploy: kubectl apply -f k8s/localstack/localstack.yaml" -ForegroundColor Red
    return
}

# 2. Delete and recreate the CloudWatch Log Group & Stream cleanly
Write-Host "`nDeleting existing CloudWatch log group..." -ForegroundColor Yellow
kubectl exec -n localstack $localstackPod -- sh -c "awslocal logs delete-log-group --log-group-name $logGroupName 2>/dev/null; awslocal logs create-log-group --log-group-name $logGroupName && awslocal logs create-log-stream --log-group-name $logGroupName --log-stream-name $logStreamName"

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Cleared all audit logs and recreated log group '$logGroupName' (stream: '$logStreamName')." -ForegroundColor Green
} else {
    Write-Host "[ERROR] Failed to clear CloudWatch logs in LocalStack." -ForegroundColor Red
}

Write-Host "=======================================================" -ForegroundColor Cyan
