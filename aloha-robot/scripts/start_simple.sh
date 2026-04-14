#!/bin/bash

# 简单的启动脚本，使用nohup运行机器人服务

echo "=== ALOHA机器人系统启动 ==="
echo "使用nohup在后台运行"
echo ""

# 检查参数
if [ $# -eq 0 ]; then
    echo "用法: $0 [can|camera|server|client|all]"
    echo ""
    echo "示例:"
    echo "  $0 can          # 使能机械臂"
    echo "  $0 camera       # 启动相机"
    echo "  $0 server       # 启动模型服务器"
    echo "  $0 client       # 启动模型客户端"
    echo "  $0 all          # 启动所有服务"
    exit 1
fi

SERVICE=$1

case $SERVICE in
    can)
        echo "使能机械臂..."
        nohup bash scripts/can.sh > can.log 2>&1 &
        echo "✓ 机械臂使能已启动"
        echo "日志文件: can.log"
        echo "PID: $!"
        ;;
        
    camera)
        echo "启动相机..."
        nohup bash scripts/start_camera.sh > camera.log 2>&1 &
        echo "✓ 相机已启动"
        echo "日志文件: camera.log"
        echo "PID: $!"
        ;;
        
    server)
        echo "启动模型Server端..."
        nohup bash scripts/start_server.sh > server.log 2>&1 &
        echo "✓ 模型Server端已启动"
        echo "日志文件: server.log"
        echo "PID: $!"
        ;;
        
    client)
        echo "启动模型Client端..."
        echo "注意：客户端需要在前台运行，将自动输入Enter键"
        bash scripts/start_client_autoenter.sh
        ;;
        
    all)
        echo "启动所有服务..."
        echo ""
        
        echo "1. 使能机械臂..."
        nohup bash scripts/can.sh > can.log 2>&1 &
        echo "   PID: $!"
        sleep 2
        
        echo "2. 启动相机..."
        nohup bash scripts/start_camera.sh > camera.log 2>&1 &
        echo "   PID: $!"
        sleep 2
        
        echo "3. 启动模型Server端..."
        nohup bash scripts/start_server.sh > server.log 2>&1 &
        echo "   PID: $!"
        sleep 2
        
        echo "4. 启动模型Client端..."
        nohup bash scripts/start_client.sh > client.log 2>&1 &
        echo "   PID: $!"
        
        echo ""
        echo "✓ 所有服务已启动"
        echo "日志文件: can.log, camera.log, server.log, client.log"
        ;;
        
    *)
        echo "错误: 未知的服务 '$SERVICE'"
        echo "可用服务: can, camera, server, client, all"
        exit 1
        ;;
esac

echo ""
echo "检查运行状态:"
echo "  ps aux | grep -E \"(can.sh|start_camera.sh|start_server.sh|start_client.sh)\" | grep -v grep"