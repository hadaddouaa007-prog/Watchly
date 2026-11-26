package com.watchly.backend.controller;

import com.watchly.backend.dto.*;
import com.watchly.backend.model.User;
import com.watchly.backend.service.AuthService;
import com.watchly.backend.service.JwtService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final JwtService jwtService;

    public AuthController(AuthService authService, JwtService jwtService) {
        this.authService = authService;
        this.jwtService = jwtService;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public UserResponse register(@Valid @RequestBody RegisterRequest req) {
        return authService.register(req);
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest req) {
        User u = authService.authenticate(req);
        String token = jwtService.generateToken(u.getId(), u.getEmail());
        return new AuthResponse(token, new UserResponse(u.getId(), u.getEmail(), u.getUsername()));
    }}