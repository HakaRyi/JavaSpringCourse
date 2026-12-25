package com.springcourse.lms.auth.controller;


import com.springcourse.lms.auth.dto.AuthResponse;
import com.springcourse.lms.auth.dto.LoginRequest;
import com.springcourse.lms.auth.dto.RegisterRequest;
import com.springcourse.lms.auth.dto.UserResponse;
import com.springcourse.lms.auth.exception.UnauthorizedException;
import com.springcourse.lms.auth.model.AuthenticatedUser;
import com.springcourse.lms.auth.security.JwtProperties;
import com.springcourse.lms.auth.service.AuthService;
import com.springcourse.lms.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseCookie;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Duration;

@RestController
@RequestMapping("/api/v1/auth")
@Tag(name = "Authentication", description = "API đăng ký, đăng nhập, cấp mới JWT (Access 15p / Refresh 7 ngày HttpOnly Cookie) và đăng xuất")
public class AuthController {

    private static final String REFRESH_COOKIE_PATH = "/api/v1/auth";

    private final AuthService authService;
    private final JwtProperties jwtProperties;

    public AuthController(AuthService authService, JwtProperties jwtProperties) {
        this.authService = authService;
        this.jwtProperties = jwtProperties;
    }

    @PostMapping("/register")
    @Operation(summary = "Đăng ký tài khoản mới và cấp cặp Access/Refresh Token")
    public ResponseEntity<ApiResponse<AuthResponse>> register(@Valid @RequestBody RegisterRequest request) {
        AuthService.AuthResult result = authService.register(request);
        ResponseCookie cookie = buildRefreshCookie(
                result.rawRefreshToken(),
                Duration.ofMillis(jwtProperties.refreshTokenExpirationMs())
        );
        return ResponseEntity.status(HttpStatus.CREATED)
                .header(HttpHeaders.SET_COOKIE, cookie.toString())
                .body(ApiResponse.ok("Đăng ký tài khoản thành công", result.response()));
    }

    @PostMapping("/login")
    @Operation(summary = "Đăng nhập bằng email/mật khẩu và cấp cặp Access/Refresh Token")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest request) {
        AuthService.AuthResult result = authService.login(request);
        ResponseCookie cookie = buildRefreshCookie(
                result.rawRefreshToken(),
                Duration.ofMillis(jwtProperties.refreshTokenExpirationMs())
        );
        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, cookie.toString())
                .body(ApiResponse.ok("Đăng nhập thành công", result.response()));
    }

    @PostMapping("/refresh")
    @Operation(summary = "Đổi Refresh Token (từ HttpOnly Cookie) lấy Access Token mới và rotate Refresh Token")
    public ResponseEntity<ApiResponse<AuthResponse>> refresh(HttpServletRequest request) {
        String rawRefreshToken = extractRefreshCookie(request);
        try {
            AuthService.AuthResult result = authService.refresh(rawRefreshToken);
            ResponseCookie cookie = buildRefreshCookie(
                    result.rawRefreshToken(),
                    Duration.ofMillis(jwtProperties.refreshTokenExpirationMs())
            );
            return ResponseEntity.ok()
                    .header(HttpHeaders.SET_COOKIE, cookie.toString())
                    .body(ApiResponse.ok("Đã làm mới phiên đăng nhập", result.response()));
        } catch (UnauthorizedException ex) {
            ResponseCookie cleared = buildRefreshCookie("", Duration.ZERO);
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .header(HttpHeaders.SET_COOKIE, cleared.toString())
                    .body(ApiResponse.error(ex.getMessage()));
        }
    }

    @PostMapping("/logout")
    @Operation(summary = "Thu hồi Refresh Token hiện tại và xóa HttpOnly Cookie")
    public ResponseEntity<ApiResponse<Void>> logout(HttpServletRequest request) {
        String rawRefreshToken = extractRefreshCookie(request);
        authService.logout(rawRefreshToken);
        ResponseCookie cleared = buildRefreshCookie("", Duration.ZERO);
        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, cleared.toString())
                .body(ApiResponse.ok("Đã đăng xuất thành công", null));
    }

    @GetMapping("/me")
    @Operation(summary = "Lấy thông tin tài khoản hiện tại từ Access Token", security = @SecurityRequirement(name = "bearerAuth"))
    public ApiResponse<UserResponse> me(@AuthenticationPrincipal AuthenticatedUser user) {
        return ApiResponse.ok(authService.getCurrentUser(user));
    }

    private ResponseCookie buildRefreshCookie(String value, Duration maxAge) {
        return ResponseCookie.from(jwtProperties.refreshCookieName(), value)
                .httpOnly(true)
                .secure(jwtProperties.refreshCookieSecure())
                .sameSite(jwtProperties.refreshCookieSameSite())
                .path(REFRESH_COOKIE_PATH)
                .maxAge(maxAge)
                .build();
    }

    private String extractRefreshCookie(HttpServletRequest request) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) {
            return null;
        }
        String targetName = jwtProperties.refreshCookieName();
        for (Cookie cookie : cookies) {
            if (targetName.equals(cookie.getName())) {
                return cookie.getValue();
            }
        }
        return null;
    }
}
