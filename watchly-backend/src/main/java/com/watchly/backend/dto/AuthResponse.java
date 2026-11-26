package com.watchly.backend.dto;

public record AuthResponse(String token, UserResponse user) {}