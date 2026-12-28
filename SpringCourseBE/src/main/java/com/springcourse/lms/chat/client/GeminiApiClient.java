package com.springcourse.lms.chat.client;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.springcourse.lms.chat.config.GeminiProperties;
import com.springcourse.lms.chat.exception.AiServiceException;
import com.springcourse.lms.chat.model.ChatMessageRole;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;

import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Component
public class GeminiApiClient implements AiModelClient {

    private static final Logger log = LoggerFactory.getLogger(GeminiApiClient.class);

    private final GeminiProperties geminiProperties;
    private final ObjectMapper objectMapper;
    private final RestClient restClient;

    public GeminiApiClient(GeminiProperties geminiProperties, ObjectMapper objectMapper) {
        this.geminiProperties = geminiProperties;
        this.objectMapper = objectMapper;

        int timeoutMs = Math.max(5, geminiProperties.getTimeoutSeconds()) * 1000;
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(Duration.ofSeconds(10));
        requestFactory.setReadTimeout(Duration.ofMillis(timeoutMs));

        this.restClient = RestClient.builder()
                .requestFactory(requestFactory)
                .build();
    }

    @Override
    public String generateReply(String systemInstruction, List<ChatTurn> turns) {
        String apiKey = geminiProperties.getApiKey();
        if (apiKey == null || apiKey.isBlank()) {
            throw new AiServiceException(
                    HttpStatus.SERVICE_UNAVAILABLE,
                    "Chưa cấu hình GEMINI_API_KEY trên Backend. Hãy thêm biến môi trường GEMINI_API_KEY để sử dụng trợ lý AI."
            );
        }

        String baseUrl = normalizeBaseUrl(geminiProperties.getBaseUrl());
        String model = geminiProperties.getModel().trim();
        String endpoint = baseUrl + "/models/" + model + ":generateContent";

        Map<String, Object> payload = buildRequestPayload(systemInstruction, turns);

        String rawResponse;
        try {
            rawResponse = restClient.post()
                    .uri(endpoint)
                    .header("x-goog-api-key", apiKey.trim())
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(payload)
                    .retrieve()
                    .body(String.class);
        } catch (RestClientResponseException ex) {
            log.error("Gemini API error status={} body={}", ex.getStatusCode(), ex.getResponseBodyAsString());
            if (ex.getStatusCode().value() == 429) {
                throw new AiServiceException(
                        HttpStatus.TOO_MANY_REQUESTS,
                        "Trợ lý AI đang đạt giới hạn lượt gọi. Vui lòng thử lại sau ít giây."
                );
            }
            if (ex.getStatusCode().value() == 401 || ex.getStatusCode().value() == 403) {
                throw new AiServiceException(
                        HttpStatus.BAD_GATEWAY,
                        "Khóa GEMINI_API_KEY không hợp lệ hoặc không có quyền truy cập model " + model + "."
                );
            }
            throw new AiServiceException(
                    HttpStatus.BAD_GATEWAY,
                    "Không thể nhận phản hồi từ Gemini API (HTTP " + ex.getStatusCode().value() + ")."
            );
        } catch (RestClientException ex) {
            log.error("Gemini API connection failed", ex);
            throw new AiServiceException(
                    HttpStatus.BAD_GATEWAY,
                    "Kết nối tới Gemini API bị gián đoạn hoặc quá thời gian chờ. Vui lòng thử lại."
            );
        }

        return extractReplyText(rawResponse);
    }

    private Map<String, Object> buildRequestPayload(String systemInstruction, List<ChatTurn> turns) {
        Map<String, Object> payload = new LinkedHashMap<>();

        if (systemInstruction != null && !systemInstruction.isBlank()) {
            payload.put("systemInstruction", Map.of(
                    "parts", List.of(Map.of("text", systemInstruction))
            ));
        }

        List<Map<String, Object>> contents = new ArrayList<>();
        for (ChatTurn turn : turns) {
            String geminiRole = turn.role() == ChatMessageRole.ASSISTANT ? "model" : "user";
            contents.add(Map.of(
                    "role", geminiRole,
                    "parts", List.of(Map.of("text", turn.content()))
            ));
        }
        payload.put("contents", contents);

        payload.put("generationConfig", Map.of(
                "temperature", 0.6,
                "maxOutputTokens", 2048
        ));

        return payload;
    }

    private String extractReplyText(String rawResponse) {
        if (rawResponse == null || rawResponse.isBlank()) {
            throw new AiServiceException(
                    HttpStatus.BAD_GATEWAY,
                    "Gemini API trả về phản hồi rỗng. Vui lòng thử lại."
            );
        }

        try {
            JsonNode root = objectMapper.readTree(rawResponse);
            JsonNode parts = root.path("candidates").path(0).path("content").path("parts");
            StringBuilder reply = new StringBuilder();
            if (parts.isArray()) {
                for (JsonNode part : parts) {
                    String text = part.path("text").asText("");
                    if (!text.isEmpty()) {
                        if (reply.length() > 0) {
                            reply.append('\n');
                        }
                        reply.append(text);
                    }
                }
            }

            String result = reply.toString().trim();
            if (result.isEmpty()) {
                throw new AiServiceException(
                        HttpStatus.BAD_GATEWAY,
                        "Gemini không tạo được nội dung trả lời cho câu hỏi này. Hãy thử diễn đạt lại."
                );
            }
            return result;
        } catch (AiServiceException ex) {
            throw ex;
        } catch (Exception ex) {
            log.error("Failed to parse Gemini API response", ex);
            throw new AiServiceException(
                    HttpStatus.BAD_GATEWAY,
                    "Không thể đọc định dạng phản hồi từ Gemini API."
            );
        }
    }

    private String normalizeBaseUrl(String baseUrl) {
        String trimmed = baseUrl == null ? "" : baseUrl.trim();
        while (trimmed.endsWith("/")) {
            trimmed = trimmed.substring(0, trimmed.length() - 1);
        }
        return trimmed;
    }
}
