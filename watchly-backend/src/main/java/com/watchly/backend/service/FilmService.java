package com.watchly.backend.service;

import com.watchly.backend.dto.*;
import com.watchly.backend.model.UserMovie;
import com.watchly.backend.repository.UserMovieRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.List;
import java.util.Set;

@Service
public class FilmService {

    private static final Set<String> STATUTS = Set.of("avoir", "encours", "vu");
    private final UserMovieRepository repo;

    public FilmService(UserMovieRepository repo) {
        this.repo = repo;
    }

    public List<UserMovie> list(String userId, String statut) {
        if (statut == null || statut.isBlank()) return repo.findByUserId(userId);
        if (!STATUTS.contains(statut)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "statut invalide (avoir, encours, vu)");
        }
        return repo.findByUserIdAndStatus(userId, statut);
    }

    public UserMovie get(String userId, String id) {
        return repo.findByIdAndUserId(id, userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Film introuvable"));
    }

    public UserMovie add(String userId, FilmCreateRequest req) {
        if (repo.existsByUserIdAndTmdbIdAndMediaType(userId, req.tmdbId(), req.mediaType())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Déjà dans ta bibliothèque");
        }
        return repo.save(UserMovie.builder()
                .userId(userId)
                .tmdbId(req.tmdbId())
                .mediaType(req.mediaType())
                .title(req.title())
                .posterPath(req.posterPath())
                .status(req.status())
                .addedAt(Instant.now())
                .build());
    }

    public UserMovie update(String userId, String id, FilmUpdateRequest req) {
        UserMovie m = get(userId, id);
        m.setStatus(req.status());
        m.setRating(req.rating());
        m.setReview(req.review());
        return repo.save(m);
    }

    public void delete(String userId, String id) {
        repo.delete(get(userId, id));
    }
}