package com.springcourse.lms.auth.security;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app.jwt")
public record JwtProperties(
        String secret,
        long accessTokenExpirationMs,
        long refreshTokenExpirationMs,
        String refreshCookieName,
        boolean refreshCookieSecure,
        String refreshCookieSameSite
) {
    public JwtProperties {
        if (refreshCookieSameSite == null || refreshCookieSameSite.isBlank()) {
            refreshCookieSameSite = "Lax";
        }
    }
}
