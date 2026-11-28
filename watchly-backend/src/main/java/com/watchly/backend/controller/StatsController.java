package com.watchly.backend.controller;

import com.watchly.backend.dto.StatsResponse;
import com.watchly.backend.service.SoapStatsService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/stats")
@Tag(name = "Statistiques", description = "Statistiques calculées par le service SOAP")
@SecurityRequirement(name = "bearerAuth")
public class StatsController {

    private final SoapStatsService soap;

    public StatsController(SoapStatsService soap) {
        this.soap = soap;
    }

    @GetMapping
    public StatsResponse stats(Authentication auth) {
        return soap.statsFor(auth.getName());
    }
}