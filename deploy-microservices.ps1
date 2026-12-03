# Helper script cho Buoc 4 (Lab 9): Tu dong deploy student-api, lay URL thuc te cua api-svc,
# cap nhat vao student-frontend.yaml va deploy student-frontend.
$ErrorActionPreference = "Stop"

Write-Host "[1/4] Deploying student-api..." -ForegroundColor Cyan
kubectl apply -f "$PSScriptRoot\student-api.yaml"
kubectl rollout status deployment/student-api --timeout=120s

Write-Host "[2/4] Getting api-svc URL from Minikube..." -ForegroundColor Cyan
Write-Host "NOTE: Voi Docker driver tren Windows, hay giu cua so nay hoac lay URL tu 'minikube service api-svc --url'." -ForegroundColor Yellow
$apiUrl = (minikube service api-svc --url | Select-Object -First 1).Trim()
if (-not $apiUrl) {
    throw "Khong lay duoc URL tu minikube service api-svc --url"
}
Write-Host "Detected API URL: $apiUrl" -ForegroundColor Green

Write-Host "[3/4] Updating student-frontend.yaml with $apiUrl..." -ForegroundColor Cyan
$frontendPath = "$PSScriptRoot\student-frontend.yaml"
$content = Get-Content $frontendPath -Raw -Encoding UTF8
$updated = $content -replace '__API_URL__', $apiUrl
Set-Content -Path $frontendPath -Value $updated -Encoding UTF8

Write-Host "[4/4] Deploying student-frontend..." -ForegroundColor Cyan
kubectl apply -f $frontendPath
kubectl rollout status deployment/student-frontend --timeout=120s

Write-Host "`nAll resources:" -ForegroundColor Green
kubectl get pods,deployments,services
Write-Host "`nChay lenh sau de mo Frontend tren trinh duyet:" -ForegroundColor Yellow
Write-Host "  minikube service frontend-svc" -ForegroundColor White
