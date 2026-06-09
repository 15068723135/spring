package com.example.demo.service;

import com.example.demo.dto.CaptchaResponse;
import org.springframework.stereotype.Service;

import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

import javax.imageio.ImageIO;

@Service
public class CaptchaService {

    private final Map<String, String> captchaStore = new HashMap<>();
    private static final int WIDTH = 120;
    private static final int HEIGHT = 40;
    private static final int CODE_LENGTH = 4;
    private static final int EXPIRE_MINUTES = 5;

    public CaptchaResponse generate() {
        String key = UUID.randomUUID().toString();
        String code = generateCode();
        String imageData = generateImage(code);

        captchaStore.put(key, code.toLowerCase());

        CaptchaResponse response = new CaptchaResponse();
        response.setKey(key);
        response.setImageData("data:image/png;base64," + imageData);
        return response;
    }

    public boolean verify(String key, String code) {
        if (key == null || code == null) {
            return false;
        }
        String stored = captchaStore.get(key);
        if (stored == null) {
            return false;
        }
        captchaStore.remove(key);
        return stored.equals(code.toLowerCase().trim());
    }

    private String generateCode() {
        String chars = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < CODE_LENGTH; i++) {
            sb.append(chars.charAt((int) (Math.random() * chars.length())));
        }
        return sb.toString();
    }

    private String generateImage(String code) {
        BufferedImage image = new BufferedImage(WIDTH, HEIGHT, BufferedImage.TYPE_INT_RGB);
        Graphics2D g2d = image.createGraphics();

        g2d.setColor(Color.WHITE);
        g2d.fillRect(0, 0, WIDTH, HEIGHT);

        for (int i = 0; i < 5; i++) {
            g2d.setColor(randomColor());
            int x1 = (int) (Math.random() * WIDTH);
            int y1 = (int) (Math.random() * HEIGHT);
            int x2 = (int) (Math.random() * WIDTH);
            int y2 = (int) (Math.random() * HEIGHT);
            g2d.drawLine(x1, y1, x2, y2);
        }

        for (int i = 0; i < 30; i++) {
            g2d.setColor(randomColor());
            int x = (int) (Math.random() * WIDTH);
            int y = (int) (Math.random() * HEIGHT);
            g2d.drawOval(x, y, 1, 1);
        }

        g2d.setColor(Color.BLACK);
        g2d.setFont(new Font("Arial", Font.BOLD, 28));
        g2d.drawString(code, 15, 30);

        g2d.dispose();

        try {
            ByteArrayOutputStream baos = new ByteArrayOutputStream();
            ImageIO.write(image, "png", baos);
            return Base64.getEncoder().encodeToString(baos.toByteArray());
        } catch (Exception e) {
            throw new RuntimeException("生成验证码图片失败", e);
        }
    }

    private Color randomColor() {
        int r = 50 + (int) (Math.random() * 150);
        int g = 50 + (int) (Math.random() * 150);
        int b = 50 + (int) (Math.random() * 150);
        return new Color(r, g, b);
    }
}
