package com.watchly.backend.model;

import lombok.*;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;
import java.time.Instant;

@Document(collection = "users")
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class User {
    @Id
    private String id;
    @Indexed(unique = true)
    private String email;
    private String username;
    private String password; // toujours le hash BCrypt, jamais le mot de passe en clair
    private Instant createdAt;
}