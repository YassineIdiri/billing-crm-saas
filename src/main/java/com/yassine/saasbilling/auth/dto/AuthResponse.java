package com.yassine.saasbilling.auth.dto;

public record AuthResponse(
        String accessToken,
        long expiresIn // en secondes
) {}

