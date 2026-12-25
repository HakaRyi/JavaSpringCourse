package com.springcourse.lms.course;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CourseControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void healthEndpointReturnsUp() throws Exception {
        mockMvc.perform(get("/api/v1/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.status").value("UP"));
    }

    @Test
    void getCoursesReturnsElevenOrderedModules() throws Exception {
        mockMvc.perform(get("/api/v1/courses"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data", hasSize(11)))
                .andExpect(jsonPath("$.data[0].moduleOrder").value(0))
                .andExpect(jsonPath("$.data[0].slug").value("module-0-java-core-va-java-21-25-hien-dai"))
                .andExpect(jsonPath("$.data[1].moduleOrder").value(1))
                .andExpect(jsonPath("$.data[1].slug").value("module-1-nen-tang-va-co-che-loi-spring-boot-4"))
                .andExpect(jsonPath("$.data[6].moduleOrder").value(6))
                .andExpect(jsonPath("$.data[6].slug").value("module-6-production-van-hanh-va-mo-rong"))
                .andExpect(jsonPath("$.data[7].moduleOrder").value(7))
                .andExpect(jsonPath("$.data[7].slug").value("l2c-l3a-ai-roadmap"))
                .andExpect(jsonPath("$.data[10].moduleOrder").value(10))
                .andExpect(jsonPath("$.data[10].slug").value("production-prompt-engineering"));
    }

    @Test
    void getCoursesFiltersByLevel() throws Exception {
        mockMvc.perform(get("/api/v1/courses").param("level", "BEGINNER"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data", hasSize(4)))
                .andExpect(jsonPath("$.data[0].slug").value("module-0-java-core-va-java-21-25-hien-dai"))
                .andExpect(jsonPath("$.data[1].slug").value("module-1-nen-tang-va-co-che-loi-spring-boot-4"))
                .andExpect(jsonPath("$.data[2].slug").value("module-2-thiet-ke-restful-api-hien-dai"))
                .andExpect(jsonPath("$.data[3].slug").value("production-prompt-engineering"));
    }

    @Test
    void getCourseBySlugIncludesLessons() throws Exception {
        mockMvc.perform(get("/api/v1/courses/module-3-du-lieu-va-toi-uu-jpa-sql"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.title").value("Mô-đun 3: Dữ liệu & Tối ưu JPA/SQL"))
                .andExpect(jsonPath("$.data.lessons", hasSize(5)))
                .andExpect(jsonPath("$.data.lessons[0].lessonOrder").value(1));
    }

    @Test
    void getCourseByUnknownSlugReturnsNotFound() throws Exception {
        mockMvc.perform(get("/api/v1/courses/non-existent"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.success").value(false));
    }
}
