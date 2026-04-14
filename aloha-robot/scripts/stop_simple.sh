#!/bin/bash

# 简单的停止脚本，停止机器人服务

echo "=== 停止机器人服务 ==="
echo ""

# 检查参数
if [ $# -eq 0 ]; then
    echo "用法: $0 [can|camera|server|client|all]"
    echo ""
    echo "示例:"
    echo "  $0 can          # 停止机械臂"
    echo "  $0 camera       # 停止相机"
    echo "  $0 server       # 停止模型服务器"
    echo "  $0 client       # 停止模型客户端"
    echo "  $0 all          # 停止所有服务"
    exit 1
fi

SERVICE=$1

case $SERVICE in
    can)
        echo "停止机械臂..."
        pkill -f "can.sh"
        echo "✓ 机械臂已停止"
        ;;
        
    camera)
        echo "停止相机..."
        pkill -f "start_camera.sh"
        echo "✓ 相机已停止"
        ;;
        
    server)
        echo "停止模型Server端..."
        pkill -f "start_server.sh"
        echo "✓ 模型Server端已停止"
        ;;
        
    client)
        echo "停止模型Client端..."
        pkill -f "start_client.sh"
        echo "✓ 模型Client端已停止"
        ;;
        
    all)
        echo "停止所有服务..."
        echo ""
        
        echo "1. 停止机械臂..."
        pkill -f "can.sh"
        
        echo "2. 停止相机..."
        pkill -f "start_camera.sh"
        
        echo "3. 停止模型Server端..."
        pkill -f "start_server.sh"
        
        echo "4. 停止模型Client端..."
        pkill -f "start_client.sh"
        
        echo ""
        echo "✓ 所有服务已停止"
        ;;
        
    *)
        echo "错误: 未知的服务 '$SERVICE'"
        echo "可用服务: can, camera, server, client, all"
        exit 1
        ;;
esac

echo ""
echo "检查是否还有进程运行:"
ps aux | grep -E "(can.sh|start_camera.sh|start_server.sh|start_client.sh)" | grep -v grep || echo "  无相关进程"