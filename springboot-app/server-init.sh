#!/bin/bash
# ============================================
# 服务器端一键初始化 + 部署脚本
# 在服务器上执行: bash init-and-deploy.sh
# ============================================

SERVER_IP="8.136.18.239"
DB_NAME="demo_db"
DB_USER="demo_user"
DB_PASS="zt54321"

echo "================================"
echo "服务器初始化与部署"
echo "================================"

# 1. 创建数据库和用户
echo "[1/4] 创建数据库..."
mysql -u root -p"zt54321" << EOF
CREATE DATABASE IF NOT EXISTS ${DB_NAME} DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';
FLUSH PRIVILEGES;
EOF
echo "数据库创建完成"

# 2. 创建应用目录
echo "[2/4] 创建应用目录..."
mkdir -p /root/springboot-app
mkdir -p /root/vue-app/dist
echo "目录创建完成"

# 3. 部署 Nginx 配置
echo "[3/4] 配置 Nginx..."
cat > /etc/nginx/conf.d/default.conf << 'EOF'
server {
    listen 80;
    server_name localhost;

    # 前端静态文件
    location / {
        root /root/vue-app/dist;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    # 后端 API 代理
    location /api/ {
        proxy_pass http://127.0.0.1:8089/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_read_timeout 60s;
    }
}
EOF

nginx -t
if [ $? -eq 0 ]; then
    systemctl reload nginx
    echo "Nginx 配置生效"
else
    echo "Nginx 配置错误，请检查"
    exit 1
fi

# 4. 启动 Spring Boot
echo "[4/4] 启动 Spring Boot 应用..."
cd /root/springboot-app
if [ -f "demo-0.0.1-SNAPSHOT.jar" ]; then
    chmod +x server-deploy.sh
    bash server-deploy.sh
else
    echo "未找到 JAR 文件，请先上传"
    echo "在本地执行: pscp demo-0.0.1-SNAPSHOT.jar root@${SERVER_IP}:/root/springboot-app/"
fi

echo ""
echo "================================"
echo "部署完成！"
echo "================================"
echo "访问地址: http://${SERVER_IP}"
echo "================================"
