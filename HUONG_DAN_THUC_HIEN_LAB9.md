# Hướng dẫn Thực hiện & Nộp bài Lab 9 (Kubernetes & Microservices)

Thư mục này đã chuẩn bị sẵn đầy đủ các file YAML và tài liệu ôn tập theo `Lab9_HuongDan.md`:
- `deployment-nginx.yaml` (Deployment 3 replicas + resource limits)
- `service-nginx-clusterip.yaml` (Service ClusterIP)
- `service-nginx.yaml` (Service NodePort `30080`)
- `service-nginx-lb.yaml` (Service LoadBalancer)
- `student-api.yaml` (Microservice Backend API + `api-svc` NodePort `30000`)
- `student-frontend.yaml` (Microservice Frontend + `frontend-svc` NodePort `30081`)
- `deploy-microservices.ps1` (Script PowerShell tự động lấy URL `api-svc` từ Minikube, điền vào `student-frontend.yaml` và deploy)
- `ON_TAP_TONG_HOP.md` (Đầy đủ Bước 7: Sơ đồ Pipeline, bảng tổng kết 9 bài, 5 câu hỏi ôn tập)

## Các bước chạy trên PowerShell (khi đã cài Docker Desktop, kubectl, Minikube)

### Bước 1: Cài đặt & Khởi động Minikube
```powershell
winget install Kubernetes.kubectl
winget install Kubernetes.minikube
minikube start --driver=docker --memory=4096 --cpus=2
minikube status
kubectl get nodes
```
*(Chụp `screenshots/01-minikube-ready.png`)*

### Bước 2: Pod, Deployment & Self-healing
```powershell
cd C:\Users\ADMIN\.gemini\antigravity\scratch\Lab9_K8s_Microservices

# Thu Pod don le
kubectl run my-first-pod --image=nginx:alpine --port=80
kubectl get pods -o wide
kubectl logs my-first-pod
kubectl delete pod my-first-pod

# Deployment 3 replicas
kubectl apply -f deployment-nginx.yaml
kubectl get deployments
kubectl get pods
```
*(Chụp `screenshots/02-deployment-pods.png`)*

```powershell
# Self-healing: xoa 1 pod bat ky -> K8s tu tao pod moi
$pod = (kubectl get pods -l app=nginx -o jsonpath='{.items[0].metadata.name}')
kubectl delete pod $pod
kubectl get pods
```
*(Chụp `screenshots/03-self-healing.png`)*

### Bước 3: Service & Networking
```powershell
kubectl apply -f service-nginx-clusterip.yaml
kubectl apply -f service-nginx.yaml
kubectl get services
minikube service nginx-service-np --url

# Thu LoadBalancer (mo them 1 cua so PowerShell khac chay: minikube tunnel)
kubectl apply -f service-nginx-lb.yaml
kubectl get svc nginx-service-lb
# Xong thi xoa rieng LoadBalancer:
kubectl delete -f service-nginx-lb.yaml
```

### Bước 4: Triển khai Microservices (Student API + Frontend)
**Cách nhanh (tự động):**
```powershell
powershell -ExecutionPolicy Bypass -File .\deploy-microservices.ps1
```
**Hoặc chạy tay từng bước:**
```powershell
kubectl apply -f student-api.yaml
minikube service api-svc --url
# Copy URL tra ve (vd http://127.0.0.1:xxxxx) thay cho __API_URL__ trong student-frontend.yaml
kubectl apply -f student-frontend.yaml
kubectl get all
minikube service frontend-svc
```
*(Chụp `screenshots/04-microservices-all.png` và `screenshots/05-frontend-browser.png`)*

### Bước 5: Scale, Rolling Update & Rollback
```powershell
# Scale len 5 -> ve 2
kubectl scale deployment student-api --replicas=5
kubectl get pods -l app=student-api
kubectl scale deployment student-api --replicas=2

# Rolling Update & Rollback
kubectl set image deployment/student-api api=node:20-alpine
kubectl rollout status deployment/student-api
kubectl rollout history deployment/student-api
kubectl rollout undo deployment/student-api
```
*(Chụp `screenshots/06-scale-update.png`)*

### Bước 6: Debug & Monitoring
```powershell
$apiPod = (kubectl get pods -l app=student-api -o jsonpath='{.items[0].metadata.name}')
kubectl logs $apiPod
kubectl describe pod $apiPod
kubectl get events --sort-by=.metadata.creationTimestamp | Select-Object -Last 10
```

### Bước 7: Ôn tập Tổng hợp & Dọn dẹp
- Mở file `ON_TAP_TONG_HOP.md` để xem sơ đồ DevOps Pipeline (chụp/xuất thành `screenshots/07-devops-pipeline.png`), bảng tổng kết 9 bài và 5 câu hỏi ôn tập.
- Khi làm xong, dừng Minikube để giải phóng RAM:
```powershell
minikube stop
```
