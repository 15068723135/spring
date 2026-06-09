package com.example.demo.config;

import com.example.demo.mapper.AuthUserMapper;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.util.HashMap;
import java.util.Map;

@Component
public class AuthInterceptor implements HandlerInterceptor {

    private final AuthUserMapper authUserMapper;
    private final ObjectMapper objectMapper;

    public AuthInterceptor(AuthUserMapper authUserMapper) {
        this.authUserMapper = authUserMapper;
        this.objectMapper = new ObjectMapper();
    }

    @Override
    public boolean preHandle(HttpServletRequest request,
                             HttpServletResponse response,
                             Object handler) throws Exception {
        String userIdStr = request.getHeader("X-User-Id");
        if (userIdStr == null || userIdStr.isEmpty()) {
            sendError(response, 401, "未登录");
            return false;
        }

        try {
            Long userId = Long.parseLong(userIdStr);
            if (authUserMapper.findById(userId) == null) {
                sendError(response, 401, "用户不存在");
                return false;
            }
            return true;
        } catch (NumberFormatException e) {
            sendError(response, 401, "无效的用户ID");
            return false;
        }
    }

    private void sendError(HttpServletResponse response, int status, String message) throws Exception {
        response.setStatus(status);
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding("UTF-8");
        Map<String, Object> result = new HashMap<>();
        result.put("code", status);
        result.put("message", message);
        objectMapper.writeValue(response.getOutputStream(), result);
    }
}
