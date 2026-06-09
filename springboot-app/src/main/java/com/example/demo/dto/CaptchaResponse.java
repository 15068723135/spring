package com.example.demo.dto;

public class CaptchaResponse {
    private String key;
    private String imageData;

    public String getKey() { return key; }
    public void setKey(String key) { this.key = key; }

    public String getImageData() { return imageData; }
    public void setImageData(String imageData) { this.imageData = imageData; }
}
