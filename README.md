# Lab 9: Kubernetes & Triển khai Microservices — Ôn tập Tổng hợp

- **Sinh viên:** Nguyễn Hồng Phúc (`DTC235180142`) — Lớp `KTPM.K22B`
- **Môn học:** Vận hành & Bảo trì Phần mềm (DevOps 2026)

## Cấu trúc thư mục
- `deployment-nginx.yaml`: Deployment 3 replicas với resource requests/limits
- `service-nginx-clusterip.yaml`, `service-nginx.yaml`, `service-nginx-lb.yaml`: Các loại Service `ClusterIP`, `NodePort` (`30080`), `LoadBalancer`
- `student-api.yaml`: Microservice Backend API (`2 replicas`) + Service `api-svc` (`NodePort 30000`)
- `student-frontend.yaml`: Microservice Frontend (`2 replicas`) + Service `frontend-svc` (`NodePort 30081`)
- `deploy-microservices.ps1`: Script tự động triển khai Microservices trên Minikube
- `ON_TAP_TONG_HOP.md`: Sơ đồ DevOps Pipeline Bài 1 → 9, bảng tổng kết 9 bài học, giải thích Load Balancing / Rolling Update & trả lời 5 câu hỏi ôn tập
- `KET_QUA_CHAY_THUC_TE.md`: Log kết quả chạy thực tế trên Minikube (`K8s v1.37.0`)
