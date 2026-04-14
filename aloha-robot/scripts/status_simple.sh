#!/bin/bash

# 简单的状态检查脚本

echo "=== 机器人系统状态检查 ==="
echo "时间: $(date)"
echo ""

# 检查进程状态
echo "1. 进程状态:"
echo "----------------------------------------"

PROCESSES=(
    "can.sh:机械臂"
    "start_camera.sh:相机"
    "serve_policy.py:模型服务器"
    "inference_pi0_fix.py:模型客户端"
)

for proc in "${PROCESSES[@]}"; do
    script=$(echo $proc | cut -d: -f1)
    name=$(echo $proc | cut -d: -f2)
    
    pid=$(ps aux | grep "$script" | grep -v grep | awk '{print $2}')
    if [ -n "$pid" ]; then
        echo "✓ $name: 运行中 (PID: $pid)"
        
        # 特殊检查
        if [ "$script" = "can.sh" ]; then
            if grep -q "使能状态: True" can.log 2>/dev/null; then
                echo "  机械臂使能状态: ✓ True"
            else
                echo "  机械臂使能状态: ✗ False 或未确认"
            fi
        fi
        
        if [ "$script" = "serve_policy.py" ]; then
            if netstat -tlnp 2>/dev/null | grep ":8000" > /dev/null; then
                echo "  服务端端口: ✓ 8000监听中"
            else
                echo "  服务端端口: ✗ 未监听"
            fi
        fi
    else
        echo "✗ $name: 未运行"
    fi
done

echo ""

# 检查日志文件
echo "2. 日志文件:"
echo "----------------------------------------"
for log in can.log camera.log server.log client.log; do
    if [ -f "$log" ]; then
        size=$(ls -lh "$log" | awk '{print $5}')
        lines=$(wc -l < "$log" 2>/dev/null || echo "0")
        echo "  $log: $size, $lines 行"
    else
        echo "  $log: 不存在"
    fi
done

echo ""

# 检查ROS状态
echo "3. ROS状态:"
echo "----------------------------------------"
if rostopic list > /dev/null 2>&1; then
    echo "✓ ROS Master: 运行正常"
    
    nodes=$(rosnode list 2>/dev/null | wc -l)
    topics=$(rostopic list 2>/dev/null | wc -l)
    
    echo "  ROS节点: $nodes 个"
    echo "  ROS话题: $topics 个"
else
    echo "✗ ROS Master: 未运行或无法连接"
fi

echo ""
echo "=== 检查完成 ==="