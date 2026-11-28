package com.watchly.backend.controller;

import com.watchly.backend.service.TmdbService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

@RestController
@RequestMapping("/api/tmdb")
@Tag(name = "TMDB", description = "Recherche et détails via TMDB")
@SecurityRequirement(name = "bearerAuth")
public class TmdbController {

    private final TmdbService tmdb;

    public TmdbController(TmdbService tmdb) {
        this.tmdb = tmdb;
    }

    private void checkType(String type) {
        if (!type.equals("movie") && !type.equals("tv")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "type doit être movie ou tv");
        }
    }

    @GetMapping("/search")
    public Map<String, Object> search(@RequestParam String query,
                                      @RequestParam(defaultValue = "1") int page) {
        if (query.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "query vide");
        }
        return tmdb.search(query.trim(), page);
    }

    @GetMapping("/{type}/popular")
    public Map<String, Object> popular(@PathVariable String type,
                                       @RequestParam(defaultValue = "1") int page) {
        checkType(type);
        return tmdb.popular(type, page);
    }

    @GetMapping("/{type}/{id}")
    public Map<String, Object> details(@PathVariable String type, @PathVariable long id) {
        checkType(type);
        return tmdb.details(type, id);
    }
}