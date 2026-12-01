package com.watchly.backend.model;

import lombok.*;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;
import java.time.Instant;

@Document(collection = "user_movies")
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class UserMovie {
    @Id
    private String id;
    private String userId;
    private Long tmdbId;
    private String mediaType;
    private String title;
    private String posterPath;
    private String status;
    private Integer rating;
    private String review;
    private Instant addedAt;
}