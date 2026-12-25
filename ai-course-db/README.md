# Kho Khóa Học AI (`ai_course_catalog`)

Cơ sở dữ liệu PostgreSQL độc lập chứa toàn bộ **66 bài học lý thuyết** được trích xuất từ [roadmap-knowledge-flow.vercel.app](https://roadmap-knowledge-flow.vercel.app/) và biên soạn lại hoàn toàn bằng tiếng Việt theo phương pháp **Problem-Driven Teaching** (học từ vấn đề gốc rễ) kết hợp **Simple Explanation** (giải thích đời thường, dễ hiểu).

Thiết kế theo chuẩn `supabase-postgres-best-practices`, đồng thời cung cấp **compatibility views** để dễ dàng tích hợp trực tiếp vào `SpringCourseBE` và sẵn sàng mở rộng thêm nhiều khóa học AI mới trong tương lai.

## Sơ đồ thực thể liên kết (ER Diagram)

```mermaid
erDiagram
    learning_tracks ||--o{ courses : contains
    courses ||--o{ course_sections : organizes
    courses ||--o{ lessons : contains
    course_sections ||--o{ lessons : groups
    lessons ||--o{ lesson_concepts : defines
    lessons ||--o{ lesson_checkins : checks
    lessons ||--o{ lesson_prerequisites : requires
    lessons ||--o{ lesson_prerequisites : unlocks

    learning_tracks {
        bigint id PK
        text slug UK
        text title
        text source_name
        text source_url
        integer display_order
    }
    courses {
        bigint id PK
        bigint track_id FK
        text slug UK
        text code UK
        text title
        text level
        integer module_order
        integer lessons_count
        text[] tags
    }
    course_sections {
        bigint id PK
        bigint course_id FK
        text slug
        text title
        integer section_order
    }
    lessons {
        bigint id PK
        bigint course_id FK
        bigint section_id FK
        text slug UK
        text source_hash UK
        integer source_page_index UK
        integer lesson_order
        text title
        text content_markdown
        jsonb diagram_summary
        tsvector search_vector
    }
    lesson_concepts {
        bigint id PK
        bigint lesson_id FK
        text concept_code
        text term_en
        text term_vi
        text simple_explanation
    }
    lesson_checkins {
        bigint id PK
        bigint lesson_id FK
        integer question_order
        text question_type
        text question
        text hint
        text answer
    }
    lesson_prerequisites {
        bigint id PK
        bigint lesson_id FK
        bigint prerequisite_lesson_id FK
        text relation_type
        text rationale
    }
```

## Cấu trúc thư mục

```text
ai-course-db/
├── migrations/
│   ├── 001_create_ai_course_catalog_schema.sql
│   └── 002_create_compatibility_views.sql
├── seeds/
│   ├── 001_seed_tracks_courses_sections.sql
│   ├── 010_seed_roadmap_lessons_part1.sql
│   ├── 011_seed_roadmap_lessons_part2.sql
│   ├── 020_seed_ai_agents_lessons_part1.sql
│   ├── 021_seed_ai_agents_lessons_part2.sql
│   ├── 030_seed_rag_lessons_part1.sql
│   ├── 031_seed_rag_lessons_part2.sql
│   ├── 040_seed_prompt_eng_lessons_part1.sql
│   ├── 041_seed_prompt_eng_lessons_part2.sql
│   └── 050_seed_lesson_prerequisites_and_counts.sql
├── scripts/
│   └── init-db.ps1
├── verify/
│   └── verify_catalog.sql
├── docker-compose.ai-db.yml
└── README.md
```

## Danh mục 4 khóa học (66 bài)

| Mã khóa | Slug | Tên khóa học | Số bài | Cấp độ |
| --- | --- | --- | ---: | --- |
| `AI-ROADMAP` | `l2c-l3a-ai-roadmap` | Lộ trình kỹ thuật AI L2c → L3a (9 tầng kiến trúc) | 13 | `INTERMEDIATE` |
| `AI-AGENTS` | `production-ai-agents` | AI Agents Thực Chiến | 15 | `ADVANCED` |
| `AI-RAG` | `production-rag-systems` | Hệ Thống RAG Thực Chiến | 19 | `INTERMEDIATE` |
| `AI-PROMPT` | `production-prompt-engineering` | Kỹ Thuật Viết Prompt Thực Chiến | 19 | `BEGINNER` |

## Cách khởi tạo & kiểm chứng

### Cách 1: Chạy trực tiếp trên PostgreSQL 16 local

```powershell
.\scripts\init-db.ps1 -DbHost localhost -DbPort 5432 -DbUser postgres -DbPassword postgres -ResetDatabase
```

### Cách 2: Chạy bằng Docker Compose (port `5434`)

```powershell
docker compose -f .\docker-compose.ai-db.yml up -d
.\scripts\init-db.ps1 -DbHost localhost -DbPort 5434 -DbUser postgres -DbPassword postgres -ResetDatabase
```

## Tích hợp nhanh với `SpringCourseBE`

Database cung cấp 2 view tương thích trực tiếp với cấu trúc bảng `courses` và `lessons` của `SpringCourseBE`:
- `v_spring_lms_courses`
- `v_spring_lms_lessons`

Và 1 view báo cáo tổng hợp:
- `v_catalog_overview`

## Cách mở rộng thêm khóa học AI mới

1. Thêm bản ghi vào `learning_tracks` (nếu là lộ trình mới) hoặc tái sử dụng `track_id` của `ai-engineering`.
2. Thêm khóa học mới vào `courses` và các nhóm mục lục vào `course_sections`.
3. Tạo file seed bài học mới trong `seeds/` (ví dụ `060_seed_fine_tuning_lessons.sql`) theo đúng cấu trúc 8 phần Problem-Driven Teaching + Simple Explanation, kèm `lesson_concepts` và `lesson_checkins`.
4. Khai báo quan hệ học trước/sau trong `lesson_prerequisites` và cập nhật lại `courses.lessons_count`, `courses.duration_hours`.
5. Chạy lại `.\scripts\init-db.ps1` và kiểm chứng với `verify/verify_catalog.sql`.
