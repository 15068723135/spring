-- 用户角色表
CREATE TABLE IF NOT EXISTS sys_role (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL UNIQUE COMMENT '角色名称',
    code        VARCHAR(50)  NOT NULL UNIQUE COMMENT '角色编码',
    description VARCHAR(200) COMMENT '角色描述',
    created_at  DATETIME     NOT NULL,
    updated_at  DATETIME     NOT NULL
);

-- 权限表
CREATE TABLE IF NOT EXISTS sys_permission (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL COMMENT '权限名称',
    code        VARCHAR(100) NOT NULL UNIQUE COMMENT '权限编码',
    type        VARCHAR(20)  NOT NULL COMMENT '类型: menu, button',
    parent_id   BIGINT DEFAULT 0 COMMENT '父级ID',
    path        VARCHAR(200) COMMENT '路由路径',
    icon        VARCHAR(100) COMMENT '图标',
    sort_order  INT DEFAULT 0 COMMENT '排序',
    created_at  DATETIME     NOT NULL,
    updated_at  DATETIME     NOT NULL
);

-- 认证用户表
CREATE TABLE IF NOT EXISTS auth_users (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    username        VARCHAR(50)  NOT NULL UNIQUE COMMENT '用户名',
    password        VARCHAR(200) NOT NULL COMMENT '密码（加密）',
    email           VARCHAR(100) COMMENT '邮箱',
    avatar          VARCHAR(500) COMMENT '头像URL',
    phone           VARCHAR(20) COMMENT '手机号',
    status          TINYINT DEFAULT 1 COMMENT '状态: 0-禁用, 1-启用',
    last_login_at   DATETIME COMMENT '最后登录时间',
    created_at      DATETIME     NOT NULL,
    updated_at      DATETIME     NOT NULL
);

-- 用户角色关联表
CREATE TABLE IF NOT EXISTS auth_user_role (
    id      BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    UNIQUE KEY uk_user_role (user_id, role_id)
);

-- 角色权限关联表
CREATE TABLE IF NOT EXISTS sys_role_permission (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    role_id         BIGINT NOT NULL,
    permission_id   BIGINT NOT NULL,
    UNIQUE KEY uk_role_permission (role_id, permission_id)
);

-- 初始化角色数据
INSERT INTO sys_role (name, code, description, created_at, updated_at) VALUES
('超级管理员', 'SUPER_ADMIN', '拥有所有权限', NOW(), NOW()),
('管理员', 'ADMIN', '常规管理权限', NOW(), NOW()),
('用户', 'USER', '普通用户权限', NOW(), NOW());

-- 初始化权限数据
INSERT INTO sys_permission (name, code, type, parent_id, path, icon, sort_order, created_at, updated_at) VALUES
('系统管理', 'SYSTEM', 'menu', 0, '/system', 'Setting', 1, NOW(), NOW()),
('用户管理', 'SYSTEM_USER', 'menu', 1, '/users', 'User', 1, NOW(), NOW()),
('角色管理', 'SYSTEM_ROLE', 'menu', 1, '/roles', 'UserFilled', 2, NOW(), NOW()),
('用户列表', 'SYSTEM_USER_LIST', 'button', 2, '', '', 1, NOW(), NOW()),
('新增用户', 'SYSTEM_USER_ADD', 'button', 2, '', '', 2, NOW(), NOW()),
('编辑用户', 'SYSTEM_USER_EDIT', 'button', 2, '', '', 3, NOW(), NOW()),
('删除用户', 'SYSTEM_USER_DELETE', 'button', 2, '', '', 4, NOW(), NOW());

-- 初始化超级管理员账户（密码: admin123）
INSERT INTO auth_users (username, password, email, avatar, phone, status, last_login_at, created_at, updated_at) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6Z5EH', 'admin@example.com', '', '', 1, NULL, NOW(), NOW());

-- 超级管理员赋权（角色1）
INSERT INTO auth_user_role (user_id, role_id) VALUES (1, 1);

-- 用户赋权（角色3）
INSERT INTO auth_user_role (user_id, role_id) VALUES (1, 3);

-- 角色1（超级管理员）赋所有权限
INSERT INTO sys_role_permission (role_id, permission_id)
SELECT 1, id FROM sys_permission;

-- 角色2（管理员）赋部分权限（用户管理）
INSERT INTO sys_role_permission (role_id, permission_id)
SELECT 2, id FROM sys_permission WHERE code LIKE 'SYSTEM%';

-- 角色3（用户）无权限
-- INSERT INTO sys_role_permission (role_id, permission_id)
-- SELECT 3, id FROM sys_permission;
