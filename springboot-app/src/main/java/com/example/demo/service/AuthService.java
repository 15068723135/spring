package com.example.demo.service;

import com.example.demo.dto.LoginRequest;
import com.example.demo.dto.LoginResponse;
import com.example.demo.entity.AuthUser;
import com.example.demo.entity.SysPermission;
import com.example.demo.entity.SysRole;
import com.example.demo.mapper.AuthUserMapper;
import com.example.demo.mapper.SysPermissionMapper;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class AuthService {

    private final AuthUserMapper authUserMapper;
    private final SysPermissionMapper permissionMapper;
    private final CaptchaService captchaService;

    public AuthService(AuthUserMapper authUserMapper,
                       SysPermissionMapper permissionMapper,
                       CaptchaService captchaService) {
        this.authUserMapper = authUserMapper;
        this.permissionMapper = permissionMapper;
        this.captchaService = captchaService;
    }

    public LoginResponse login(LoginRequest request) {
        if (!captchaService.verify(request.getCaptchaKey(), request.getCaptchaCode())) {
            throw new RuntimeException("验证码错误或已过期");
        }

        AuthUser user = authUserMapper.findByUsername(request.getUsername());
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }

        if (!user.getPassword().equals(request.getPassword())) {
            throw new RuntimeException("密码错误");
        }

        if (user.getStatus() != null && user.getStatus() == 0) {
            throw new RuntimeException("账号已被禁用");
        }

        authUserMapper.updateLastLogin(user.getId());

        List<String> roles = authUserMapper.findRoleCodes(user.getId());
        List<String> permissions = authUserMapper.findPermissionCodes(user.getId());

        String token = UUID.randomUUID().toString();

        LoginResponse response = new LoginResponse();
        response.setToken(token);
        response.setUserId(user.getId());
        response.setUsername(user.getUsername());
        response.setAvatar(user.getAvatar());
        response.setRoles(roles);
        response.setPermissions(permissions);
        response.setLoginTime(LocalDateTime.now());

        return response;
    }

    public List<String> getUserPermissions(Long userId) {
        return authUserMapper.findPermissionCodes(userId);
    }

    public List<SysPermission> getUserMenus(Long userId) {
        return permissionMapper.findByUserId(userId);
    }

    public boolean checkPermission(Long userId, String permissionCode) {
        List<String> codes = authUserMapper.findPermissionCodes(userId);
        return codes.contains(permissionCode);
    }
}
