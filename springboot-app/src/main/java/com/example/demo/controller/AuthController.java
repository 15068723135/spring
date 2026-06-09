package com.example.demo.controller;

import com.example.demo.dto.CaptchaResponse;
import com.example.demo.dto.LoginRequest;
import com.example.demo.dto.LoginResponse;
import com.example.demo.entity.SysPermission;
import com.example.demo.mapper.AuthUserMapper;
import com.example.demo.service.AuthService;
import com.example.demo.service.CaptchaService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final CaptchaService captchaService;
    private final AuthUserMapper authUserMapper;

    public AuthController(AuthService authService,
                          CaptchaService captchaService,
                          AuthUserMapper authUserMapper) {
        this.authService = authService;
        this.captchaService = captchaService;
        this.authUserMapper = authUserMapper;
    }

    @PostMapping("/login")
    public ResponseEntity<LoginResponse> login(@RequestBody LoginRequest request) {
        LoginResponse response = authService.login(request);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/captcha")
    public ResponseEntity<CaptchaResponse> captcha() {
        CaptchaResponse response = captchaService.generate();
        return ResponseEntity.ok(response);
    }

    @GetMapping("/userinfo")
    public ResponseEntity<LoginResponse> userinfo(
            @RequestHeader("X-User-Id") Long userId) {
        List<String> roles = authUserMapper.findRoleCodes(userId);
        List<String> permissions = authUserMapper.findPermissionCodes(userId);

        LoginResponse response = new LoginResponse();
        response.setUserId(userId);
        response.setRoles(roles);
        response.setPermissions(permissions);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/menus")
    public ResponseEntity<List<SysPermission>> menus(
            @RequestHeader("X-User-Id") Long userId) {
        List<SysPermission> menus = authService.getUserMenus(userId);
        return ResponseEntity.ok(menus);
    }

    @GetMapping("/check-permission")
    public ResponseEntity<Boolean> checkPermission(
            @RequestHeader("X-User-Id") Long userId,
            @RequestParam String code) {
        boolean has = authService.checkPermission(userId, code);
        return ResponseEntity.ok(has);
    }
}
