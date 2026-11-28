package com.watchly.backend.dto;

import jakarta.validation.constraints.*;

public record FilmCreateRequest(
        @NotNull Long tmdbId,
        @NotBlank @Pattern(regexp = "movie|tv") String mediaType,
        @NotBlank String title,
        String posterPath,
        @NotBlank @Pattern(regexp = "avoir|encours|vu") String status) {}