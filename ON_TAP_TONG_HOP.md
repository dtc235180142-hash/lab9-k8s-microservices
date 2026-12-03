# Bước 7: Ôn tập Tổng hợp — DevOps Pipeline Hoàn chỉnh (Lab 9)

## 7.1 Sơ đồ DevOps Pipeline End-to-End (Bài 1 → Bài 9)

```mermaid
flowchart LR
    A["1. Plan & Code<br/>VS Code, Git Flow<br/>(Bài 2, 5)"] --> B["2. Infra & Config<br/>Terraform + Ansible<br/>(Bài 3, 4)"]
    B --> C["3. CI Pipeline<br/>Jenkins + Maven<br/>Unit Test JUnit<br/>(Bài 7)"]
    C --> D["4. Security & Quality<br/>SonarQube (SAST)<br/>OWASP ZAP (DAST)<br/>Postman (Bài 6, 7)"]
    D --> E["5. Artifact & Registry<br/>Nexus Repository (.jar)<br/>Docker Build + Docker Hub<br/>(Bài 7, 8)"]
    E --> F["6. CD & Orchestration<br/>Jenkins CD -> Kubernetes<br/>Minikube Pods/Services<br/>(Bài 8, 9)"]
    F --> G["7. Operate & Monitor<br/>kubectl logs / top<br/>Rolling Update & Rollback<br/>(Bài 1, 9)"]
    G -.-> A
```

## 7.2 Bảng Tổng kết 9 Bài học

| Bài | Chủ đề | Công cụ chính | Trạng thái | Kỹ năng đạt được |
|:---:|--------|-------------|:----------:|------------------|
| 1 | Tổng quan DevOps | GitHub Actions, GitHub Pages | ✅ | Hiểu quy trình DevOps và tạo CI/CD pipeline đầu tiên |
| 2 | Nguyên tắc CALMS | VS Code, Git, Docker | ✅ | Culture, Automation, Lean, Measurement, Sharing |
| 3 | Infrastructure as Code (IaC) | Terraform, AWS | ✅ | Khởi tạo & quản lý hạ tầng bằng code |
| 4 | Configuration Management | Ansible | ✅ | Tự động hóa cấu hình server hàng loạt |
| 5 | Version Control | Git, GitHub | ✅ | Quản lý nhánh (Git Flow), Pull Request & Code Review |
| 6 | Testing & Security | Postman, OWASP ZAP, SonarQube | ✅ | Kiểm thử API, SAST (tĩnh) và DAST (động) |
| 7 | Continuous Integration (CI) | Jenkins, Maven, Nexus, SonarQube | ✅ | Tự động Checkout → Build → Test → Scan → Package → Publish |
| 8 | Continuous Delivery/Deployment (CD) | Docker, Docker Compose, Docker Hub, Jenkins | ✅ | Đóng gói multi-stage image, push registry & tự động deploy |
| 9 | Container Orchestration | Kubernetes, Minikube, kubectl | ✅ | Triển khai Microservices, Service Discovery, Scale, Rolling Update & Rollback |

## 7.3 Giải thích Cơ chế Kubernetes Service (Bước 3.3)

### 1. Cân bằng tải (Load Balancing)
- Khi nhiều yêu cầu từ Client gửi tới Service, Kubernetes Service tự động phân phối lưu lượng đều đến các Pod khỏe mạnh khớp `selector` (vd: `app: nginx`).
- Các Pod có địa chỉ IP động và thay đổi mỗi lần tạo lại; Service cung cấp một địa chỉ IP/DNS ổn định để Client kết nối mà không cần biết IP từng Pod.

### 2. Thay thế Pod không gián đoạn (Rolling Update)
- Khi cập nhật phiên bản mới (vd: V1 → V2), Deployment tạo dần từng Pod V2 trước khi xóa Pod V1.
- Service tự động cập nhật danh sách Endpoint: chỉ chuyển request sang Pod V2 khi Pod đã `Ready`, còn Pod V1 xử lý nốt request đang mở rồi mới tắt — đảm bảo **zero downtime**.

### 3. So sánh các loại Service
| Type | Phạm vi truy cập | Trường hợp sử dụng |
|------|------------------|--------------------|
| `ClusterIP` | Chỉ bên trong cluster | Giao tiếp nội bộ giữa các microservice (vd: Backend ↔ Database) |
| `NodePort` | Từ bên ngoài qua `<NodeIP>:<30000-32767>` | Môi trường dev/test, debug cục bộ |
| `LoadBalancer` | Từ bên ngoài qua External IP (port 80/443) | Môi trường production (Cloud hoặc `minikube tunnel`) |

## 7.4 Trả lời 5 Câu hỏi Ôn tập

1. **Terraform khác Ansible như thế nào? Khi nào dùng cái nào?**
   - **Terraform** là công cụ **Provisioning (IaC)**: tạo và quản lý hạ tầng (VM, VPC, Load Balancer, RDS...).
   - **Ansible** là công cụ **Configuration Management**: cài đặt phần mềm, cấu hình OS và triển khai ứng dụng bên trong các server đã có.
   - Thường dùng kết hợp: Terraform tạo server trước, Ansible cấu hình server sau.

2. **CI và CD khác nhau thế nào?**
   - **CI (Continuous Integration):** Tự động hóa việc merge code, biên dịch, chạy unit test và quét chất lượng code mỗi khi có commit để đảm bảo code không lỗi.
   - **CD (Continuous Delivery/Deployment):** Tự động đóng gói artifact/Docker image và triển khai lên môi trường staging/production sau khi CI pass.

3. **SAST và DAST khác nhau như thế nào?**
   - **SAST (Static Application Security Testing — vd: SonarQube):** Phân tích tĩnh trực tiếp trên mã nguồn mà **không cần chạy ứng dụng**, phát hiện sớm bug, code smells và lỗ hổng bảo mật khi build.
   - **DAST (Dynamic Application Security Testing — vd: OWASP ZAP):** Kiểm thử bảo mật từ bên ngoài bằng cách gửi request tấn công vào **ứng dụng đang chạy**, phát hiện lỗ hổng cấu hình, XSS, SQLi ở runtime.

4. **Tại sao cần Kubernetes khi đã có Docker?**
   - **Docker** giải quyết việc đóng gói và chạy từng container riêng lẻ trên một máy.
   - **Kubernetes (K8s)** giải quyết bài toán vận hành quy mô lớn trên nhiều máy (cluster): tự động **self-healing** (khởi động lại Pod lỗi), **auto-scaling**, **service discovery & load balancing**, **rolling update** và **rollback** không downtime.

5. **DevOps pipeline của bạn có những giai đoạn nào?**
   - Vòng đời khép kín gồm: **Plan → Code → Build → Test (Unit + SAST/DAST) → Release/Package (Nexus/Docker Hub) → Deploy (K8s) → Operate → Monitor** (phản hồi lại bước Plan).
