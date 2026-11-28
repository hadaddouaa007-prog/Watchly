package com.watchly.backend.dto;

import jakarta.validation.constraints.*;

public record FilmUpdateRequest(
        @NotBlank @Pattern(regexp = "avoir|encours|vu", message = "avoir, encours ou vu") String status,
        @Min(1) @Max(10) Integer rating,
        @Size(max = 1000) String review) {}