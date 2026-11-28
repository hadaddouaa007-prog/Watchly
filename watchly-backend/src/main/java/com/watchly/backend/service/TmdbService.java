package com.watchly.backend.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;

@Service
public class TmdbService {

    private final RestClient client = RestClient.builder()
            .baseUrl("https://api.themoviedb.org/3").build();
    private final String apiKey;

    public TmdbService(@Value("${tmdb.api-key}") String apiKey) {
        this.apiKey = apiKey;
    }

    private Map<String, Object> fetch(String uri, Object... vars) {
        try {
            return client.get().uri(uri, vars).retrieve()
                    .body(new ParameterizedTypeReference<Map<String, Object>>() {});
        } catch (HttpClientErrorException.NotFound e) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Introuvable sur TMDB");
        } catch (RestClientException e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "TMDB indisponible");
        }
    }

    /** Recherche films + séries (les personnes sont filtrées). */
    public Map<String, Object> search(String query, int page) {
        Map<String, Object> data = fetch(
                "/search/multi?api_key={k}&language=fr-FR&include_adult=false&query={q}&page={p}",
                apiKey, query, page);
        if (data != null && data.get("results") instanceof List<?> list) {
            data.put("results", list.stream()
                    .filter(x -> x instanceof Map<?, ?> m
                            && ("movie".equals(m.get("media_type")) || "tv".equals(m.get("media_type"))))
                    .toList());
        }
        return data;
    }

    public Map<String, Object> popular(String type, int page) {
        return fetch("/{t}/popular?api_key={k}&language=fr-FR&page={p}", type, apiKey, page);
    }

    public Map<String, Object> details(String type, long id) {
        return fetch("/{t}/{id}?api_key={k}&language=fr-FR&append_to_response=credits",
                type, id, apiKey);
    }
}