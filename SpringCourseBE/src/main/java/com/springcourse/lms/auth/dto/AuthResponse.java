package com.springcourse.lms.auth.dto;

public record AuthResponse(
        String accessToken,
        long accessTokenExpiresInSeconds,
        UserResponse user
) {
}
