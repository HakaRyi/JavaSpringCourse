package com.springcourse.lms.quiz;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.repository.CourseRepository;
import com.springcourse.lms.lesson.model.Lesson;
import com.springcourse.lms.lesson.repository.LessonRepository;
import com.springcourse.lms.quiz.model.Quiz;
import com.springcourse.lms.quiz.model.QuizOption;
import com.springcourse.lms.quiz.model.QuizQuestion;
import com.springcourse.lms.quiz.model.QuizType;
import com.springcourse.lms.quiz.repository.QuizQuestionRepository;
import com.springcourse.lms.quiz.repository.QuizRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.greaterThan;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.notNullValue;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class QuizControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private LessonRepository lessonRepository;

    @Autowired
    private QuizRepository quizRepository;

    @Autowired
    private QuizQuestionRepository questionRepository;

    private void completeFirstNLessonsOfCourse(String courseSlug, String token, int count) throws Exception {
        Course course = courseRepository.findBySlugAndPublishedTrue(courseSlug).orElseThrow();
        List<Lesson> lessons = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(course.getId());
        int targetCount = Math.min(Math.max(0, count), lessons.size());
        for (int i = 0; i < targetCount; i++) {
            mockMvc.perform(put("/api/v1/lessons/" + lessons.get(i).getSlug() + "/progress")
                            .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content("{\"completed\": true}"))
                    .andExpect(status().isOk());
        }
    }

    private void completeCourseLessons(String courseSlug, String token, int skipLastCount) throws Exception {
        Course course = courseRepository.findBySlugAndPublishedTrue(courseSlug).orElseThrow();
        List<Lesson> lessons = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(course.getId());
        int targetCount = Math.max(0, lessons.size() - skipLastCount);
        completeFirstNLessonsOfCourse(courseSlug, token, targetCount);
    }

    private String registerAndGetToken(String email) throws Exception {
        String registerBody = """
                {
                  "fullName": "Quiz Test User",
                  "email": "%s",
                  "password": "password123",
                  "learningGoal": "Backend Junior"
                }
                """.formatted(email);

        MvcResult result = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerBody))
                .andExpect(status().isCreated())
                .andReturn();

        JsonNode json = objectMapper.readTree(result.getResponse().getContentAsString());
        return json.path("data").path("accessToken").asText();
    }

    @Test
    void allElevenCoursesHaveExamWithAtLeastTenQuestionsAndAtLeastTwoMiniQuizzes() {
        List<Course> courses = courseRepository.findByPublishedTrueOrderByModuleOrderAsc();
        assertThat(courses).hasSize(11);

        for (Course course : courses) {
            List<Quiz> quizzes = quizRepository.findPublishedByCourseSlugOrdered(course.getSlug());
            List<Quiz> exams = quizzes.stream().filter(q -> q.getQuizType() == QuizType.EXAM).toList();
            List<Quiz> miniQuizzes = quizzes.stream().filter(q -> q.getQuizType() == QuizType.MINI_QUIZ).toList();

            assertThat(exams)
                    .as("Course %s should have exactly 1 EXAM", course.getSlug())
                    .hasSize(1);
            assertThat(miniQuizzes)
                    .as("Course %s should have at least 2 MINI_QUIZ checkpoints", course.getSlug())
                    .hasSizeGreaterThanOrEqualTo(2);

            Quiz exam = exams.getFirst();
            List<QuizQuestion> examQuestions = questionRepository.findAllByQuizIdWithOptionsOrdered(exam.getId());
            assertThat(examQuestions)
                    .as("Exam %s must have at least 10 questions", exam.getSlug())
                    .hasSizeGreaterThanOrEqualTo(10);

            for (Quiz quiz : quizzes) {
                List<QuizQuestion> questions = questionRepository.findAllByQuizIdWithOptionsOrdered(quiz.getId());
                for (QuizQuestion q : questions) {
                    assertThat(q.getOptions())
                            .as("Question %s#%d must have 4 options", quiz.getSlug(), q.getQuestionOrder())
                            .hasSize(4);
                    long correctCount = q.getOptions().stream().filter(QuizOption::isCorrect).count();
                    assertThat(correctCount)
                            .as("Question %s#%d must have exactly 1 correct option", quiz.getSlug(), q.getQuestionOrder())
                            .isEqualTo(1);
                }
            }
        }
    }

    @Test
    void publicQuizCatalogReturnsElevenExamsAndRequiresAuthToTake() throws Exception {
        mockMvc.perform(get("/api/v1/quizzes").param("type", "EXAM"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data", hasSize(11)))
                .andExpect(jsonPath("$.data[0].questionCount").value(10));

        mockMvc.perform(get("/api/v1/courses/module-1-nen-tang-va-co-che-loi-spring-boot-4/quizzes"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(3)));

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void examAndMiniQuizAreLockedUntilRequiredLessonsAreCompleted() throws Exception {
        String courseSlug = "module-1-nen-tang-va-co-che-loi-spring-boot-4";
        String token = registerAndGetToken("quiz-lock@springleaf.dev");

        mockMvc.perform(get("/api/v1/quizzes")
                        .param("type", "EXAM")
                        .param("courseSlug", courseSlug)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].unlocked").value(false))
                .andExpect(jsonPath("$.data[0].courseCompleted").value(false))
                .andExpect(jsonPath("$.data[0].courseCompletedLessons").value(0))
                .andExpect(jsonPath("$.data[0].courseTotalLessons").value(greaterThan(0)));

        mockMvc.perform(get("/api/v1/courses/" + courseSlug + "/quizzes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].slug").value("quiz-m1-c1-ioc-lifecycle"))
                .andExpect(jsonPath("$.data[0].unlocked").value(false));

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/v1/quizzes/exam-module-1-spring-core/attempts")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"answers\": [], \"durationSeconds\": 10}"))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/v1/quizzes/quiz-m1-c1-ioc-lifecycle")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/v1/quizzes/quiz-m1-c1-ioc-lifecycle/attempts")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"answers\": [], \"durationSeconds\": 10}"))
                .andExpect(status().isForbidden());

        // Complete only lesson 1 of 2 required for quiz-m1-c1-ioc-lifecycle (afterLessonOrder = 2)
        completeFirstNLessonsOfCourse(courseSlug, token, 1);

        mockMvc.perform(get("/api/v1/quizzes/quiz-m1-c1-ioc-lifecycle")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isForbidden());

        // Complete lesson 2 -> mini-quiz unlocks, while full exam stays locked
        completeFirstNLessonsOfCourse(courseSlug, token, 2);

        mockMvc.perform(get("/api/v1/quizzes/quiz-m1-c1-ioc-lifecycle")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true));

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isForbidden());

        // Complete all lessons except the last 1 -> exam still locked
        completeCourseLessons(courseSlug, token, 1);

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isForbidden());

        // Complete all lessons -> exam unlocks
        completeCourseLessons(courseSlug, token, 0);

        mockMvc.perform(get("/api/v1/quizzes")
                        .param("type", "EXAM")
                        .param("courseSlug", courseSlug)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].unlocked").value(true))
                .andExpect(jsonPath("$.data[0].courseCompleted").value(true));

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true));
    }

    @Test
    void moduleZeroExamAndMiniQuizzesUnlockWhenAllElevenLessonsAreCompleted() throws Exception {
        String courseSlug = "module-0-java-core-va-java-21-25-hien-dai";
        Course course = courseRepository.findBySlugAndPublishedTrue(courseSlug).orElseThrow();
        List<Lesson> lessons = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(course.getId());
        assertThat(lessons).hasSize(11);

        String token = registerAndGetToken("quiz-m0-done@springleaf.dev");
        completeCourseLessons(courseSlug, token, 0);

        mockMvc.perform(get("/api/v1/courses/" + courseSlug + "/quizzes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(4)))
                .andExpect(jsonPath("$.data[0].slug").value("quiz-m0-c1-oop-collections-generics"))
                .andExpect(jsonPath("$.data[0].unlocked").value(true))
                .andExpect(jsonPath("$.data[1].slug").value("quiz-m0-c2-exception-optional-stream"))
                .andExpect(jsonPath("$.data[1].unlocked").value(true))
                .andExpect(jsonPath("$.data[2].slug").value("quiz-m0-c3-modern-java-jvm-loom"))
                .andExpect(jsonPath("$.data[2].unlocked").value(true))
                .andExpect(jsonPath("$.data[3].slug").value("exam-module-0-java-core"))
                .andExpect(jsonPath("$.data[3].unlocked").value(true))
                .andExpect(jsonPath("$.data[3].courseCompleted").value(true))
                .andExpect(jsonPath("$.data[3].courseCompletedLessons").value(11))
                .andExpect(jsonPath("$.data[3].courseTotalLessons").value(11));

        mockMvc.perform(get("/api/v1/quizzes/exam-module-0-java-core")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true))
                .andExpect(jsonPath("$.data.courseCompleted").value(true));
    }

    @Test
    void examHidesCorrectAnswersWhileMiniQuizExposesThemForImmediateFeedback() throws Exception {
        String token = registerAndGetToken("quiz-visibility@springleaf.dev");
        completeCourseLessons("module-1-nen-tang-va-co-che-loi-spring-boot-4", token, 0);

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.questions", hasSize(10)))
                .andExpect(jsonPath("$.data.questions[0].correctOptionKey").value(nullValue()))
                .andExpect(jsonPath("$.data.questions[0].explanationMarkdown").value(nullValue()));

        mockMvc.perform(get("/api/v1/quizzes/quiz-m1-c1-ioc-lifecycle")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.questions", hasSize(3)))
                .andExpect(jsonPath("$.data.questions[0].correctOptionKey").value(notNullValue()))
                .andExpect(jsonPath("$.data.questions[0].explanationMarkdown").value(notNullValue()));
    }

    @Test
    void submitAttemptGradesSavesHistoryAndEnforcesOwnership() throws Exception {
        String ownerToken = registerAndGetToken("quiz-owner@springleaf.dev");
        String otherToken = registerAndGetToken("quiz-other@springleaf.dev");
        completeCourseLessons("module-1-nen-tang-va-co-che-loi-spring-boot-4", ownerToken, 0);

        Quiz exam = quizRepository.findBySlugAndPublishedTrueWithCourse("exam-module-1-spring-core")
                .orElseThrow();
        List<QuizQuestion> questions = questionRepository.findAllByQuizIdWithOptionsOrdered(exam.getId());

        List<Map<String, Object>> answers = new ArrayList<>();
        for (int i = 0; i < questions.size(); i++) {
            QuizQuestion q = questions.get(i);
            String chosenKey = i < 8
                    ? q.getOptions().stream().filter(QuizOption::isCorrect).findFirst().orElseThrow().getOptionKey()
                    : q.getOptions().stream().filter(o -> !o.isCorrect()).findFirst().orElseThrow().getOptionKey();
            answers.add(Map.of("questionId", q.getId(), "selectedOptionKey", chosenKey));
        }

        String body = objectMapper.writeValueAsString(Map.of(
                "answers", answers,
                "durationSeconds", 185
        ));

        MvcResult submitResult = mockMvc.perform(post("/api/v1/quizzes/exam-module-1-spring-core/attempts")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + ownerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalQuestions").value(10))
                .andExpect(jsonPath("$.data.correctCount").value(8))
                .andExpect(jsonPath("$.data.scorePercent").value(80))
                .andExpect(jsonPath("$.data.passed").value(true))
                .andExpect(jsonPath("$.data.reviews", hasSize(10)))
                .andReturn();

        long attemptId = objectMapper.readTree(submitResult.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        mockMvc.perform(get("/api/v1/quizzes")
                        .param("type", "EXAM")
                        .param("courseSlug", "module-1-nen-tang-va-co-che-loi-spring-boot-4")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + ownerToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].attemptsCount").value(1))
                .andExpect(jsonPath("$.data[0].bestScorePercent").value(80))
                .andExpect(jsonPath("$.data[0].passed").value(true));

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core/attempts/" + attemptId)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + ownerToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.scorePercent").value(80));

        mockMvc.perform(get("/api/v1/quizzes/exam-module-1-spring-core/attempts/" + attemptId)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + otherToken))
                .andExpect(status().isNotFound());
    }
}
