package com.watchly.backend.controller;

import com.watchly.backend.dto.*;
import com.watchly.backend.model.UserMovie;
import com.watchly.backend.service.FilmService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/films")
@Tag(name = "Bibliothèque", description = "Films et séries de l'utilisateur")
@SecurityRequirement(name = "bearerAuth")
public class FilmController {

    private final FilmService service;

    public FilmController(FilmService service) {
        this.service = service;
    }

    @GetMapping
    public List<UserMovie> list(Authentication auth,
                                @RequestParam(required = false) String statut) {
        return service.list(auth.getName(), statut);
    }

    @GetMapping("/{id}")
    public UserMovie get(Authentication auth, @PathVariable String id) {
        return service.get(auth.getName(), id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public UserMovie add(Authentication auth, @Valid @RequestBody FilmCreateRequest req) {
        return service.add(auth.getName(), req);
    }

    @PutMapping("/{id}")
    public UserMovie update(Authentication auth, @PathVariable String id,
                            @Valid @RequestBody FilmUpdateRequest req) {
        return service.update(auth.getName(), id, req);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(Authentication auth, @PathVariable String id) {
        service.delete(auth.getName(), id);
    }
}