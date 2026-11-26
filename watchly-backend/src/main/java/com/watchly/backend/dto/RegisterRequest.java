package com.watchly.backend.dto;

import jakarta.validation.constraints.*;

public record RegisterRequest(
        @NotBlank @Email String email,
        @NotBlank @Size(min = 2, max = 30) String username,
        @NotBlank @Size(min = 6, message = "6 caractères minimum") String password,
        @NotBlank String confirmPassword) {}