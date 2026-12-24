# Java & Spring Boot LMS

Nền tảng học trực tuyến (LMS) cho khóa học Java và Java Spring Boot, được tổ chức theo mô hình monorepo gồm Backend (Spring Boot 3 + PostgreSQL + Flyway) và Frontend (React + Vite + TypeScript + Tailwind CSS).

## Cấu trúc thư mục

```text
JavaSpringCourse/
├── SpringCourseBE/       # Backend: Java 21, Spring Boot 3, JPA, Flyway, PostgreSQL, Swagger
├── SpringCourseFE/       # Frontend: React 19/18, Vite, TypeScript, Tailwind CSS, TanStack Query
├── docker-compose.yml    # PostgreSQL 16 cho môi trường local
├── .env.example          # Mẫu biến môi trường dùng chung
└── README.md
```

## Yêu cầu môi trường

- **Java**: OpenJDK 21 LTS
- **Node.js**: v22+ (kèm npm)
- **Docker Desktop**: để chạy PostgreSQL local

## Hướng dẫn chạy nhanh

### 1. Khởi động PostgreSQL

```powershell
docker compose up -d
```

> Lưu ý: Container Docker PostgreSQL được ánh xạ sang cổng host **`5433`** (`5433:5432`) để tránh xung đột nếu máy đã cài sẵn PostgreSQL chạy ở cổng `5432`.

Kiểm tra container đang chạy khỏe:

```powershell
docker compose ps
```

### 2. Chạy Backend (`SpringCourseBE`)

```powershell
cd SpringCourseBE
.\mvnw.cmd spring-boot:run
```

- API base URL: `http://localhost:8080/api/v1`
- Health check: `http://localhost:8080/api/v1/health`
- Danh sách 6 khóa học (Mô-đun 1 → 6): `http://localhost:8080/api/v1/courses`
- Chi tiết khóa học kèm bài học: `http://localhost:8080/api/v1/courses/{slug}`
- Danh sách bài học của khóa học: `http://localhost:8080/api/v1/courses/{courseSlug}/lessons`
- Chi tiết bài học 8 phần Problem-Driven Teaching + câu hỏi tự kiểm tra: `http://localhost:8080/api/v1/lessons/{slug}`
- Cập nhật tiến độ & ghi chú cá nhân: `PUT http://localhost:8080/api/v1/lessons/{slug}/progress`
- Tổng hợp tiến độ toàn lộ trình: `http://localhost:8080/api/v1/progress/summary`
- Swagger UI: `http://localhost:8080/swagger-ui.html`

Chạy test backend (sử dụng H2 in-memory, không cần Docker):

```powershell
cd SpringCourseBE
.\mvnw.cmd test
```

### 3. Chạy Frontend (`SpringCourseFE`)

```powershell
cd SpringCourseFE
npm install
npm run dev
```

Mở trình duyệt tại: `http://localhost:5173`

## Biến môi trường

Xem file `.env.example` ở thư mục gốc. Nếu cần tùy chỉnh URL API cho Frontend, tạo file `SpringCourseFE/.env` với nội dung:

```env
VITE_API_BASE_URL=http://localhost:8080/api/v1
```
