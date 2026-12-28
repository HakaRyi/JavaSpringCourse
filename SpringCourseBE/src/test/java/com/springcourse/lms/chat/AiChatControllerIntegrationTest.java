package com.springcourse.lms.chat;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.springcourse.lms.chat.client.AiModelClient;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AiChatControllerIntegrationTest {

    private static final String SAMPLE_LESSON_SLUG = "ioc-di-va-application-context";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockitoBean
    private AiModelClient aiModelClient;

    private String registerAndGetToken(String email) throws Exception {
        String registerBody = """
                {
                  "fullName": "Chat Test Learner",
                  "email": "%s",
                  "password": "password123",
                  "learningGoal": "Spring Boot"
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
    void unauthenticatedChatRequestsReturnUnauthorized() throws Exception {
        mockMvc.perform(get("/api/v1/chat/messages"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(post("/api/v1/chat/messages")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "message": "IoC là gì?"
                                }
                                """))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void sendMessagePersistsHistoryIsolatesContextsAppendsNoteAndClears() throws Exception {
        String token = registerAndGetToken("ai-chat-flow@springleaf.dev");

        String mockedReply = "- **IoC**: Spring tự quản lý vòng đời Bean.\n- **DI**: Ưu tiên Constructor Injection.";
        when(aiModelClient.generateReply(anyString(), anyList())).thenReturn(mockedReply);

        String sendBody = """
                {
                  "message": "Tóm tắt bài này thành note ngắn gọn giúp mình",
                  "lessonSlug": "%s",
                  "mode": "note"
                }
                """.formatted(SAMPLE_LESSON_SLUG);

        mockMvc.perform(post("/api/v1/chat/messages")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(sendBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.userMessage.role").value("USER"))
                .andExpect(jsonPath("$.data.assistantMessage.role").value("ASSISTANT"))
                .andExpect(jsonPath("$.data.assistantMessage.content").value(mockedReply));

        ArgumentCaptor<String> systemPromptCaptor = ArgumentCaptor.forClass(String.class);
        verify(aiModelClient).generateReply(systemPromptCaptor.capture(), anyList());
        assertThat(systemPromptCaptor.getValue())
                .contains("NGỮ CẢNH BÀI HỌC ĐANG XEM")
                .contains("CHẾ ĐỘ TẠO NOTE")
                .contains("IoC");

        mockMvc.perform(get("/api/v1/chat/messages")
                        .param("lessonSlug", SAMPLE_LESSON_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(2)));

        mockMvc.perform(get("/api/v1/chat/messages")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(0)));

        String appendBody = """
                {
                  "noteContent": "- **IoC**: Spring tự quản lý Bean"
                }
                """;

        mockMvc.perform(post("/api/v1/chat/lessons/{lessonSlug}/append-note", SAMPLE_LESSON_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(appendBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.personalNotes").value("- **IoC**: Spring tự quản lý Bean"));

        mockMvc.perform(get("/api/v1/lessons/{slug}", SAMPLE_LESSON_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.progress.personalNotes").value("- **IoC**: Spring tự quản lý Bean"));

        mockMvc.perform(delete("/api/v1/chat/messages")
                        .param("lessonSlug", SAMPLE_LESSON_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true));

        mockMvc.perform(get("/api/v1/chat/messages")
                        .param("lessonSlug", SAMPLE_LESSON_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(0)));
    }
}
