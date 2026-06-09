package com.example.demo.service;

import com.example.demo.model.User;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * 用户服务类
 */
@Service
public class UserService {

    // 模拟数据库存储
    private List<User> users = new ArrayList<>();
    
    // 初始化一些测试数据
    public UserService() {
        users.add(new User(1L, "张三", "zhangsan@example.com", 25));
        users.add(new User(2L, "李四", "lisi@example.com", 30));
        users.add(new User(3L, "王五", "wangwu@example.com", 28));
    }

    /**
     * 获取所有用户
     */
    public List<User> getAllUsers() {
        return users;
    }

    /**
     * 根据ID获取用户
     */
    public Optional<User> getUserById(Long id) {
        return users.stream()
                .filter(user -> user.getId().equals(id))
                .findFirst();
    }

    /**
     * 添加用户
     */
    public User addUser(User user) {
        // 生成ID
        Long newId = users.stream()
                .mapToLong(User::getId)
                .max()
                .orElse(0L) + 1;
        user.setId(newId);
        users.add(user);
        return user;
    }

    /**
     * 更新用户
     */
    public Optional<User> updateUser(Long id, User userDetails) {
        return getUserById(id).map(user -> {
            user.setUsername(userDetails.getUsername());
            user.setEmail(userDetails.getEmail());
            user.setAge(userDetails.getAge());
            return user;
        });
    }

    /**
     * 删除用户
     */
    public boolean deleteUser(Long id) {
        return users.removeIf(user -> user.getId().equals(id));
    }

}