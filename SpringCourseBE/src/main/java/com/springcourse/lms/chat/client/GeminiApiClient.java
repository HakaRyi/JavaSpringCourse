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

import java.net.URI;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Component
public class GeminiApiClient implements AiModelClient {

    private static final Logger log = LoggerFactory.getLogger(GeminiApiClient.class);
    private static final List<String> FALLBACK_MODELS = List.of(
            "gemini-3.5-flash-lite",
            "gemini-3.8-flash",
            "gemini-2.5-flash-lite"
    );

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
        List<String> candidateModels = buildCandidateModels(geminiProperties.getModel());
        Map<String, Object> payload = buildRequestPayload(systemInstruction, turns);

        RestClientResponseException lastNotFound = null;
        String lastModel = candidateModels.get(0);

        for (String model : candidateModels) {
            lastModel = model;
            URI endpoint = URI.create(baseUrl + "/models/" + model + ":generateContent");
            try {
                String rawResponse = restClient.post()
                        .uri(endpoint)
                        .header("x-goog-api-key", apiKey.trim())
                        .contentType(MediaType.APPLICATION_JSON)
                        .body(payload)
                        .retrieve()
                        .body(String.class);
                return extractReplyText(rawResponse);
            } catch (RestClientResponseException ex) {
                int statusCode = ex.getStatusCode().value();
                log.error("Gemini API error model={} status={} body={}", model, statusCode, ex.getResponseBodyAsString());
                if (statusCode == 404) {
                    lastNotFound = ex;
                    log.warn("Gemini model '{}' returned 404; trying next fallback model if available", model);
                    continue;
                }
                if (statusCode == 429) {
                    throw new AiServiceException(
                            HttpStatus.TOO_MANY_REQUESTS,
                            "Trợ lý AI đang đạt giới hạn lượt gọi. Vui lòng thử lại sau ít giây."
                    );
                }
                if (statusCode == 401 || statusCode == 403) {
                    throw new AiServiceException(
                            HttpStatus.BAD_GATEWAY,
                            "Khóa GEMINI_API_KEY không hợp lệ hoặc không có quyền truy cập model " + model + "."
                    );
                }
                throw new AiServiceException(
                        HttpStatus.BAD_GATEWAY,
                        "Không thể nhận phản hồi từ Gemini API (HTTP " + statusCode + ")."
                );
            } catch (RestClientException ex) {
                log.error("Gemini API connection failed for model={}", model, ex);
                throw new AiServiceException(
                        HttpStatus.BAD_GATEWAY,
                        "Kết nối tới Gemini API bị gián đoạn hoặc quá thời gian chờ. Vui lòng thử lại."
                );
            }
        }

        String detail = extractGeminiErrorMessage(lastNotFound);
        throw new AiServiceException(
                HttpStatus.BAD_GATEWAY,
                "Model Gemini không khả dụng (" + lastModel + ", HTTP 404)"
                        + (detail.isEmpty() ? ". Hãy kiểm tra biến GEMINI_MODEL trên Backend." : ": " + detail)
        );
    }

    private List<String> buildCandidateModels(String configuredModel) {
        Set<String> models = new LinkedHashSet<>();
        String normalized = normalizeModelName(configuredModel);
        if (!normalized.isEmpty()) {
            models.add(normalized);
        }
        models.addAll(FALLBACK_MODELS);
        return new ArrayList<>(models);
    }

    private String normalizeModelName(String model) {
        if (model == null) {
            return "";
        }
        String trimmed = model.trim();
        if (trimmed.startsWith("models/")) {
            trimmed = trimmed.substring("models/".length());
        }
        return trimmed;
    }

    private String extractGeminiErrorMessage(RestClientResponseException ex) {
        if (ex == null) {
            return "";
        }
        String body = ex.getResponseBodyAsString();
        if (body == null || body.isBlank()) {
            return "";
        }
        try {
            JsonNode root = objectMapper.readTree(body);
            return root.path("error").path("message").asText("").trim();
        } catch (Exception ignored) {
            return "";
        }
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
