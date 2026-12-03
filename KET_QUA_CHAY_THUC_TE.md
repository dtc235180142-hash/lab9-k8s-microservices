# Kết quả Chạy Kiểm chứng Thực tế — Lab 9 (Kubernetes & Minikube)

## 1. Khởi động Cluster Minikube (`v1.39.0` / Kubernetes `v1.37.0`)
```
NAME       STATUS   ROLES           AGE   VERSION   INTERNAL-IP    OS-IMAGE                         CONTAINER-RUNTIME
minikube   Ready    control-plane   40s   v1.37.0   192.168.49.2   Debian GNU/Linux 12 (bookworm)   containerd://2.3.4
```

## 2. Pod, Deployment (3 Replicas) & Self-healing
- Imperative Pod `my-first-pod`: `1/1 Running` (`10.244.0.3`), sau đó xóa sạch.
- Deployment `nginx-deployment`: `3/3` pods `Running`.
- Self-healing: xóa pod `nginx-deployment-5f884bcbd9-4cs6x` → Kubernetes tự động tạo ngay pod mới `nginx-deployment-5f884bcbd9-c98wl` đảm bảo đủ `3/3 Running`.

## 3. Services (`ClusterIP`, `NodePort`, `LoadBalancer`)
```
NAME               TYPE           CLUSTER-IP       EXTERNAL-IP   PORT(S)        AGE
kubernetes         ClusterIP      10.96.0.1        <none>        443/TCP        53s
nginx-service      ClusterIP      10.108.205.17    <none>        80/TCP         0s
nginx-service-lb   LoadBalancer   10.100.143.138   <pending>     80:31020/TCP   0s
nginx-service-np   NodePort       10.104.80.81     <none>        80:30080/TCP   0s
```

## 4. Microservices (`student-api` + `student-frontend`)
```
NAME                               READY   UP-TO-DATE   AVAILABLE
deployment.apps/nginx-deployment   3/3     3            3
deployment.apps/student-api        2/2     2            2
deployment.apps/student-frontend   2/2     2            2

NAME                       TYPE        CLUSTER-IP       PORT(S)
service/api-svc            NodePort    10.108.24.54     3000:30000/TCP
service/frontend-svc       NodePort    10.100.148.247   80:30081/TCP
```
- Kết nối từ `student-frontend` sang `http://api-svc:3000/api/students` (Service Discovery):
  ```json
  {"success":true,"data":[{"id":"SV001","name":"Nguyen Van A","grade":"K20"},{"id":"SV002","name":"Tran Thi B","grade":"K20"},{"id":"SV003","name":"Le Van C","grade":"K21"}]}
  ```
- Health check `http://api-svc:3000/api/health`:
  ```json
  {"status":"OK","service":"student-api"}
  ```

## 5. Scale, Rolling Update & Rollback
- Scale `student-api` lên `5/5 Running` pods (`5s6wq`, `d5htm`, `kqrbj`, `nbwwd`, `vj5sv`), sau đó scale về `2/2`.
- Rolling Update `student-api` từ `node:18-alpine` sang `node:20-alpine` không downtime (`REVISION 1 -> REVISION 2`).
- Rollback thành công về phiên bản trước bằng `kubectl rollout undo deployment/student-api`.

## 6. Debug Logs & Dọn dẹp
- `kubectl logs` pod `student-api`: `API running on :3000`.
- Đã dừng cluster gọn bằng `minikube stop`.
