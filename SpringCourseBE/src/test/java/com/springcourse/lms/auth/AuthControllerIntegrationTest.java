package com.springcourse.lms.auth;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class AuthControllerIntegrationTest {

    private static final String COOKIE_NAME = "springleaf_refresh_token";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void registerLoginRefreshRotateAndLogoutWorkEndToEnd() throws Exception {
        String email = "auth-flow@springleaf.dev";
        String registerBody = """
                {
                  "fullName": "Nguyen Minh Tuan",
                  "email": "%s",
                  "password": "password123",
                  "learningGoal": "Backend Junior"
                }
                """.formatted(email);

        // 1. Register -> 201 + HttpOnly cookie (7 days = 604800s) + accessToken (15 min = 900s)
        MvcResult registerResult = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerBody))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.accessToken").isNotEmpty())
                .andExpect(jsonPath("$.data.accessTokenExpiresInSeconds").value(900))
                .andExpect(jsonPath("$.data.user.email").value(email))
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("HttpOnly")))
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("Max-Age=604800")))
                .andReturn();

        Cookie firstRefreshCookie = registerResult.getResponse().getCookie(COOKIE_NAME);
        assertThat(firstRefreshCookie).isNotNull();
        String firstRefreshValue = firstRefreshCookie.getValue();

        // 2. Duplicate email -> 409 Conflict
        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerBody))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.success").value(false));

        // 3. Wrong password -> 401
        mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "email": "%s",
                                  "password": "wrong-password"
                                }
                                """.formatted(email)))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.success").value(false));

        // 4. Login -> 200
        MvcResult loginResult = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "email": "%s",
                                  "password": "password123"
                                }
                                """.formatted(email)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.accessToken").isNotEmpty())
                .andReturn();

        JsonNode loginJson = objectMapper.readTree(loginResult.getResponse().getContentAsString());
        String accessToken = loginJson.path("data").path("accessToken").asText();
        Cookie loginRefreshCookie = loginResult.getResponse().getCookie(COOKIE_NAME);
        assertThat(loginRefreshCookie).isNotNull();

        // 5. /me without token -> 401
        mockMvc.perform(get("/api/v1/auth/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.success").value(false));

        // 6. /me with Bearer token -> 200
        mockMvc.perform(get("/api/v1/auth/me")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.email").value(email))
                .andExpect(jsonPath("$.data.fullName").value("Nguyen Minh Tuan"))
                .andExpect(jsonPath("$.data.learningGoal").value("Backend Junior"));

        // 7. Refresh rotates token -> 200 with new cookie
        MvcResult refreshResult = mockMvc.perform(post("/api/v1/auth/refresh")
                        .cookie(loginRefreshCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.accessToken").isNotEmpty())
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("Max-Age=604800")))
                .andReturn();

        Cookie rotatedCookie = refreshResult.getResponse().getCookie(COOKIE_NAME);
        assertThat(rotatedCookie).isNotNull();
        assertThat(rotatedCookie.getValue()).isNotEqualTo(loginRefreshCookie.getValue());

        // 8. Reusing old revoked refresh cookie -> 401 & clears cookie
        mockMvc.perform(post("/api/v1/auth/refresh")
                        .cookie(loginRefreshCookie))
                .andExpect(status().isUnauthorized())
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("Max-Age=0")));

        // 9. Logout clears cookie and revokes token
        mockMvc.perform(post("/api/v1/auth/logout")
                        .cookie(new Cookie(COOKIE_NAME, firstRefreshValue)))
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("Max-Age=0")));
    }

    @Test
    void protectedEndpointsReturn401WhenUnauthenticated() throws Exception {
        mockMvc.perform(get("/api/v1/lessons/ioc-di-va-application-context"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/v1/progress/summary"))
                .andExpect(status().isUnauthorized());
    }
}
