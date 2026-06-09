package com.example.demo.mapper;

import com.example.demo.entity.SysPermission;
import org.apache.ibatis.annotations.*;

@Mapper
public interface SysPermissionMapper {

    @Select("SELECT * FROM sys_permission WHERE code = #{code}")
    SysPermission findByCode(@Param("code") String code);

    @Select("SELECT * FROM sys_permission ORDER BY sort_order")
    java.util.List<SysPermission> findAll();

    @Select("SELECT DISTINCT p.* FROM sys_permission p " +
            "JOIN sys_role_permission srp ON p.id = srp.permission_id " +
            "JOIN auth_user_role aur ON aur.role_id = srp.role_id " +
            "WHERE aur.user_id = #{userId} " +
            "ORDER BY p.sort_order")
    java.util.List<SysPermission> findByUserId(@Param("userId") Long userId);

    @Select("SELECT p.* FROM sys_permission p " +
            "JOIN sys_role_permission srp ON p.id = srp.permission_id " +
            "WHERE srp.role_id = #{roleId} " +
            "ORDER BY p.sort_order")
    java.util.List<SysPermission> findByRoleId(@Param("roleId") Long roleId);
}
