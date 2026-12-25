package com.springcourse.lms.lesson;


import com.springcourse.lms.lesson.model.Lesson;
import com.springcourse.lms.lesson.model.LessonCheckin;
import com.springcourse.lms.lesson.repository.LessonCheckinRepository;
import com.springcourse.lms.lesson.repository.LessonRepository;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.springcourse.lms.course.model.Course;
import com.springcourse.lms.course.repository.CourseRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class LessonAndProgressIntegrationTest {

    private static final Pattern FENCED_CODE_BLOCK = Pattern.compile("```[a-zA-Z]*\\s*\\n([\\s\\S]*?)```");
    private static final Pattern LINE_COMMENT = Pattern.compile("(?m)(^|\\s)//");
    private static final Pattern BLOCK_COMMENT = Pattern.compile("(?m)(^|\\s)/\\*");

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private LessonRepository lessonRepository;

    @Autowired
    private LessonCheckinRepository checkinRepository;

    private record TestAuth(String accessToken, String learnerKey) {
    }

    private TestAuth registerAndGetAuth(String email) throws Exception {
        String registerBody = """
                {
                  "fullName": "Lesson Test User",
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
        String token = json.path("data").path("accessToken").asText();
        long userId = json.path("data").path("user").path("id").asLong();
        return new TestAuth(token, "user:" + userId);
    }

    @Test
    void curriculumContainsElevenCoursesOneHundredSevenLessonsAndTwoHundredTwentyFourCheckinsWithEightPartFramework() {
        List<Course> courses = courseRepository.findByPublishedTrueOrderByModuleOrderAsc();
        assertThat(courses).hasSize(11);

        List<Lesson> allLessons = lessonRepository.findAllPublishedWithCourseOrdered();
        assertThat(allLessons).hasSize(107);

        for (Course course : courses) {
            List<Lesson> courseLessons = lessonRepository.findByCourseIdAndPublishedTrueOrderByLessonOrderAsc(course.getId());
            int expectedLessons = switch (course.getModuleOrder()) {
                case 0 -> 11;
                case 7 -> 13;
                case 8 -> 15;
                case 9, 10 -> 19;
                default -> 5;
            };
            assertThat(courseLessons)
                    .as("Course %s should have %d lessons", course.getSlug(), expectedLessons)
                    .hasSize(expectedLessons);
        }

        long totalCheckins = checkinRepository.count();
        assertThat(totalCheckins).isEqualTo(224);

        for (Lesson lesson : allLessons) {
            String md = lesson.getContentMarkdown();
            for (int section = 1; section <= 8; section++) {
                assertThat(md)
                        .as("Lesson %s must contain section ## %d.", lesson.getSlug(), section)
                        .contains("## " + section + ".");
            }

            Matcher matcher = FENCED_CODE_BLOCK.matcher(md);
            while (matcher.find()) {
                String code = matcher.group(1);
                assertThat(LINE_COMMENT.matcher(code).find())
                        .as("Lesson %s code block must not contain // comments:\n%s", lesson.getSlug(), code)
                        .isFalse();
                assertThat(BLOCK_COMMENT.matcher(code).find())
                        .as("Lesson %s code block must not contain /* comments:\n%s", lesson.getSlug(), code)
                        .isFalse();
            }

            List<LessonCheckin> checkins = checkinRepository.findByLessonIdOrderByQuestionOrderAsc(lesson.getId());
            assertThat(checkins)
                    .as("Lesson %s should have at least 2 check-ins", lesson.getSlug())
                    .hasSizeGreaterThanOrEqualTo(2);
        }
    }

    @Test
    void getCourseLessonsReturnsFiveOrderedLessons() throws Exception {
        mockMvc.perform(get("/api/v1/courses/module-1-nen-tang-va-co-che-loi-spring-boot-4/lessons"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data", hasSize(5)))
                .andExpect(jsonPath("$.data[0].slug").value("ioc-di-va-application-context"))
                .andExpect(jsonPath("$.data[4].slug").value("jspecify-null-safety-va-java-hien-dai"));
    }

    @Test
    void getLessonDetailReturnsCheckinsAndNavigationWhenAuthenticated() throws Exception {
        mockMvc.perform(get("/api/v1/lessons/ioc-di-va-application-context"))
                .andExpect(status().isUnauthorized());

        TestAuth auth = registerAndGetAuth("lesson-detail@springleaf.dev");

        mockMvc.perform(get("/api/v1/lessons/ioc-di-va-application-context")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + auth.accessToken()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.checkins", hasSize(2)))
                .andExpect(jsonPath("$.data.previousLessonSlug").value(nullValue()))
                .andExpect(jsonPath("$.data.nextLessonSlug").value("bean-lifecycle-va-scopes"))
                .andExpect(jsonPath("$.data.progress.completed").value(false));
    }

    @Test
    void updateLessonProgressUsesJwtPrincipalAndReflectsInSummaryAndCourses() throws Exception {
        String body = """
                {
                  "learnerKey": "spoofed-client-key",
                  "completed": true,
                  "personalNotes": "Da hieu Constructor Injection va ApplicationContext"
                }
                """;

        mockMvc.perform(put("/api/v1/lessons/ioc-di-va-application-context/progress")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isUnauthorized());

        TestAuth auth = registerAndGetAuth("lesson-progress@springleaf.dev");

        mockMvc.perform(put("/api/v1/lessons/ioc-di-va-application-context/progress")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + auth.accessToken())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.completed").value(true))
                .andExpect(jsonPath("$.data.personalNotes").value("Da hieu Constructor Injection va ApplicationContext"))
                .andExpect(jsonPath("$.data.learnerKey").value(auth.learnerKey()));

        mockMvc.perform(get("/api/v1/progress/summary")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + auth.accessToken()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalCourses").value(11))
                .andExpect(jsonPath("$.data.totalLessons").value(107))
                .andExpect(jsonPath("$.data.completedLessons").value(1))
                .andExpect(jsonPath("$.data.overallProgressPercent").value(1))
                .andExpect(jsonPath("$.data.nextRecommendedLessonSlug").value("oop-interface-va-composition"))
                .andExpect(jsonPath("$.data.courses[1].completedLessons").value(1))
                .andExpect(jsonPath("$.data.courses[1].progressPercent").value(20));

        mockMvc.perform(get("/api/v1/courses")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + auth.accessToken()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[1].completedLessonsCount").value(1))
                .andExpect(jsonPath("$.data[1].progressPercent").value(20));
    }
}
