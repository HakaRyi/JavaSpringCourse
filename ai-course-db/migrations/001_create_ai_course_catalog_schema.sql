CREATE TABLE IF NOT EXISTS learning_tracks (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    slug TEXT NOT NULL UNIQUE,
    title TEXT NOT NULL,
    subtitle TEXT NOT NULL,
    description TEXT NOT NULL,
    source_name TEXT NOT NULL,
    source_url TEXT NOT NULL,
    display_order INTEGER NOT NULL CHECK (display_order > 0),
    published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS courses (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    track_id BIGINT NOT NULL REFERENCES learning_tracks(id) ON DELETE CASCADE,
    slug TEXT NOT NULL UNIQUE,
    code TEXT NOT NULL UNIQUE,
    title TEXT NOT NULL,
    subtitle TEXT NOT NULL,
    description TEXT NOT NULL,
    level TEXT NOT NULL CHECK (level IN ('BEGINNER', 'INTERMEDIATE', 'ADVANCED')),
    module_order INTEGER NOT NULL CHECK (module_order > 0),
    duration_hours INTEGER NOT NULL CHECK (duration_hours > 0),
    lessons_count INTEGER NOT NULL DEFAULT 0 CHECK (lessons_count >= 0),
    instructor_name TEXT NOT NULL,
    thumbnail_url TEXT,
    tech_stack TEXT NOT NULL,
    prerequisites TEXT,
    learning_outcomes TEXT,
    source_url TEXT,
    tags TEXT[] NOT NULL DEFAULT '{}',
    published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_courses_track_id ON courses (track_id);
CREATE INDEX IF NOT EXISTS idx_courses_published_level ON courses (published, level);
CREATE INDEX IF NOT EXISTS idx_courses_tags ON courses USING GIN (tags);

CREATE TABLE IF NOT EXISTS course_sections (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    slug TEXT NOT NULL,
    title TEXT NOT NULL,
    subtitle TEXT,
    section_order INTEGER NOT NULL CHECK (section_order > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_course_sections_course_slug UNIQUE (course_id, slug),
    CONSTRAINT uq_course_sections_course_order UNIQUE (course_id, section_order)
);

CREATE INDEX IF NOT EXISTS idx_course_sections_course_id ON course_sections (course_id);

CREATE TABLE IF NOT EXISTS lessons (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    section_id BIGINT REFERENCES course_sections(id) ON DELETE SET NULL,
    slug TEXT NOT NULL UNIQUE,
    source_hash TEXT NOT NULL UNIQUE,
    source_page_index INTEGER NOT NULL UNIQUE CHECK (source_page_index >= 0),
    lesson_order INTEGER NOT NULL CHECK (lesson_order > 0),
    title TEXT NOT NULL,
    summary TEXT NOT NULL,
    estimated_minutes INTEGER NOT NULL CHECK (estimated_minutes > 0),
    teaching_goal TEXT NOT NULL,
    problem_statement TEXT NOT NULL,
    simple_definition TEXT NOT NULL,
    everyday_analogy TEXT NOT NULL,
    content_markdown TEXT NOT NULL,
    key_takeaways TEXT NOT NULL,
    next_problem_bridge TEXT,
    diagram_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
    published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    search_vector TSVECTOR GENERATED ALWAYS AS (
        to_tsvector(
            'simple',
            coalesce(title, '') || ' ' ||
            coalesce(summary, '') || ' ' ||
            coalesce(teaching_goal, '') || ' ' ||
            coalesce(problem_statement, '') || ' ' ||
            coalesce(content_markdown, '')
        )
    ) STORED,
    CONSTRAINT uq_lessons_course_order UNIQUE (course_id, lesson_order)
);

CREATE INDEX IF NOT EXISTS idx_lessons_course_order ON lessons (course_id, lesson_order);
CREATE INDEX IF NOT EXISTS idx_lessons_section_id ON lessons (section_id);
CREATE INDEX IF NOT EXISTS idx_lessons_search_vector ON lessons USING GIN (search_vector);
CREATE INDEX IF NOT EXISTS idx_lessons_diagram_summary ON lessons USING GIN (diagram_summary);

CREATE TABLE IF NOT EXISTS lesson_concepts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    concept_code TEXT,
    term_en TEXT NOT NULL,
    term_vi TEXT NOT NULL,
    simple_explanation TEXT NOT NULL,
    why_it_exists TEXT NOT NULL,
    apply_when TEXT,
    best_practice TEXT,
    pitfalls TEXT,
    concept_order INTEGER NOT NULL CHECK (concept_order > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_lesson_concepts_order UNIQUE (lesson_id, concept_order)
);

CREATE INDEX IF NOT EXISTS idx_lesson_concepts_lesson_id ON lesson_concepts (lesson_id);
CREATE INDEX IF NOT EXISTS idx_lesson_concepts_term_en ON lesson_concepts (term_en);

CREATE TABLE IF NOT EXISTS lesson_checkins (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    question_order INTEGER NOT NULL CHECK (question_order > 0),
    question_type TEXT NOT NULL CHECK (question_type IN ('PREDICTION', 'REFLECTION', 'DEBUGGING')),
    question TEXT NOT NULL,
    hint TEXT NOT NULL,
    answer TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_lesson_checkins_order UNIQUE (lesson_id, question_order)
);

CREATE INDEX IF NOT EXISTS idx_lesson_checkins_lesson_id ON lesson_checkins (lesson_id);

CREATE TABLE IF NOT EXISTS lesson_prerequisites (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    prerequisite_lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    relation_type TEXT NOT NULL CHECK (relation_type IN ('BUILDS_ON', 'SOLVES_PROBLEM_FROM', 'RELATED_TO')),
    rationale TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_lesson_prerequisites_pair UNIQUE (lesson_id, prerequisite_lesson_id),
    CONSTRAINT chk_lesson_prerequisites_not_self CHECK (lesson_id <> prerequisite_lesson_id)
);

CREATE INDEX IF NOT EXISTS idx_lesson_prereq_lesson_id ON lesson_prerequisites (lesson_id);
CREATE INDEX IF NOT EXISTS idx_lesson_prereq_prereq_id ON lesson_prerequisites (prerequisite_lesson_id);
