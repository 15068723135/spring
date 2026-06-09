package com.example.demo.mapper;

import com.example.demo.entity.AuthUser;
import org.apache.ibatis.annotations.*;

@Mapper
public interface AuthUserMapper {

    @Select("SELECT * FROM auth_users WHERE username = #{username}")
    AuthUser findByUsername(@Param("username") String username);

    @Select("SELECT * FROM auth_users WHERE id = #{id}")
    AuthUser findById(@Param("id") Long id);

    @Update("UPDATE auth_users SET password = #{password}, updated_at = NOW() WHERE id = #{id}")
    int updatePassword(@Param("id") Long id, @Param("password") String password);

    @Update("UPDATE auth_users SET last_login_at = NOW(), updated_at = NOW() WHERE id = #{id}")
    int updateLastLogin(@Param("id") Long id);

    @Select("SELECT u.*, r.code AS role_code FROM auth_users u " +
            "LEFT JOIN auth_user_role ur ON u.id = ur.user_id " +
            "LEFT JOIN sys_role r ON ur.role_id = r.id " +
            "WHERE u.username = #{username}")
    AuthUser findWithRole(@Param("username") String username);

    @Select("SELECT r.code FROM sys_role r " +
            "JOIN auth_user_role ur ON ur.role_id = r.id " +
            "WHERE ur.user_id = #{userId}")
    java.util.List<String> findRoleCodes(@Param("userId") Long userId);

    @Select("SELECT p.code FROM sys_permission p " +
            "JOIN sys_role_permission srp ON p.id = srp.permission_id " +
            "JOIN auth_user_role aur ON aur.role_id = srp.role_id " +
            "WHERE aur.user_id = #{userId}")
    java.util.List<String> findPermissionCodes(@Param("userId") Long userId);

    @Select("SELECT DISTINCT r.* FROM sys_role r " +
            "JOIN auth_user_role aur ON aur.role_id = r.id " +
            "WHERE aur.user_id = #{userId}")
    java.util.List<com.example.demo.entity.SysRole> findRoles(@Param("userId") Long userId);
}
