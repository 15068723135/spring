#!/bin/bash
# 部署脚本：重启 Spring Boot 应用
# 使用方法：在服务器上执行 bash deploy.sh

APP_DIR="/root/springboot-app"
APP_NAME="demo-0.0.1-SNAPSHOT.jar"
APP_JAR="$APP_DIR/$APP_NAME"

echo "================================"
echo "开始部署 Spring Boot 应用"
echo "================================"

# 停止旧进程
echo "查找并停止旧进程..."
PID=$(ps -ef | grep "$APP_NAME" | grep -v grep | awk '{print $2}')
if [ ! -z "$PID" ]; then
    echo "找到旧进程 PID: $PID，正在停止..."
    kill $PID
    sleep 5
    # 检查是否已停止
    if ps -p $PID > /dev/null; then
        echo "进程未停止，强制终止..."
        kill -9 $PID
        sleep 2
    fi
    echo "旧进程已停止"
else
    echo "没有运行中的旧进程"
fi

# 启动新应用
echo "启动新应用..."
nohup java -jar "$APP_JAR" > "$APP_DIR/app.log" 2>&1 &
echo $! > "$APP_DIR/app.pid"
echo "应用已启动，PID: $(cat $APP_DIR/app.pid)"

# 等待启动
echo "等待应用启动..."
sleep 15

# 检查进程
if ps -p $(cat $APP_DIR/app.pid) > /dev/null; then
    echo "================================"
    echo "部署成功！应用正在运行"
    echo "================================"
    echo "访问地址: http://8.136.18.239"
    echo "查看日志: tail -f $APP_DIR/app.log"
    echo "================================"
else
    echo "================================"
    echo "部署失败，请检查日志: $APP_DIR/app.log"
    echo "================================"
    tail -n 30 "$APP_DIR/app.log"
fi
