package com.watchly.backend.repository;

import com.watchly.backend.model.UserMovie;
import org.springframework.data.mongodb.repository.MongoRepository;
import java.util.List;
import java.util.Optional;

public interface UserMovieRepository extends MongoRepository<UserMovie, String> {
    List<UserMovie> findByUserId(String userId);
    List<UserMovie> findByUserIdAndStatus(String userId, String status);
    Optional<UserMovie> findByIdAndUserId(String id, String userId);
    boolean existsByUserIdAndTmdbIdAndMediaType(String userId, Long tmdbId, String mediaType);
}