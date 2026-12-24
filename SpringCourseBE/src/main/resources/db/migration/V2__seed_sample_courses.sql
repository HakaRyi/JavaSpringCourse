INSERT INTO courses (
    slug,
    title,
    subtitle,
    description,
    level,
    duration_hours,
    lessons_count,
    instructor_name,
    thumbnail_url,
    published
) VALUES
(
    'java-core-oop-thuc-chien',
    'Java Core & OOP Thực Chiến',
    'Nắm vững nền tảng Java 21, lập trình hướng đối tượng, Collections và Stream API.',
    'Khóa học giúp bạn xây dựng tư duy lập trình Java vững chắc từ cơ bản đến thực hành. Nội dung bao gồm cú pháp Java 21, nguyên lý OOP, SOLID, Collections Framework, Generics, Exception Handling, Lambda và Stream API thông qua các bài tập thực tế.',
    'BEGINNER',
    18,
    32,
    'Nguyễn Minh Quân',
    NULL,
    TRUE
),
(
    'spring-boot-3-rest-api-toan-tap',
    'Spring Boot 3 & REST API Toàn Tập',
    'Thiết kế và triển khai backend chuẩn production với Spring Web, JPA, Flyway và PostgreSQL.',
    'Đi sâu vào hệ sinh thái Spring Boot 3: IoC/DI, kiến trúc Controller-Service-Repository theo feature, Spring Data JPA, tối ưu truy vấn, Bean Validation, xử lý lỗi tập trung với RestControllerAdvice, quản lý schema bằng Flyway và tài liệu hóa API với OpenAPI/Swagger.',
    'INTERMEDIATE',
    26,
    45,
    'Trần Thu Hà',
    NULL,
    TRUE
),
(
    'spring-security-jwt-chuyen-sau',
    'Spring Security & JWT Chuyên Sâu',
    'Bảo mật ứng dụng web và REST API hiện đại với RBAC, JWT, Refresh Token và OAuth2.',
    'Học cách thiết kế luồng xác thực và phân quyền an toàn trong Spring Security 6. Khóa học hướng dẫn cấu hình SecurityFilterChain, mã hóa mật khẩu với BCrypt, quản lý JWT access/refresh token, phân quyền theo vai trò học viên/admin và phòng chống các lỗ hổng phổ biến.',
    'INTERMEDIATE',
    16,
    28,
    'Lê Hoàng Nam',
    NULL,
    TRUE
),
(
    'microservices-voi-spring-cloud',
    'Microservices với Spring Cloud',
    'Xây dựng hệ thống phân tán chịu tải cao với API Gateway, Kafka, Docker và Observability.',
    'Dành cho lập trình viên muốn nâng tầm kiến trúc hệ thống backend. Bạn sẽ tách monolith thành các microservices độc lập, triển khai Service Discovery, Spring Cloud Gateway, giao tiếp bất đồng bộ với Kafka, distributed tracing, circuit breaker và đóng gói bằng Docker.',
    'ADVANCED',
    30,
    50,
    'Phạm Đức Anh',
    NULL,
    TRUE
);
