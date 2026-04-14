#!/bin/bash

# 自动输入Enter的客户端启动脚本
# 解决客户端需要在前台接收Enter键的问题

echo "=== 启动模型客户端（自动输入Enter）==="
echo "时间: $(date)"
echo ""

# 检查服务端是否运行
echo "检查模型服务端状态..."
if ! netstat -tlnp 2>/dev/null | grep ":8000" > /dev/null; then
    echo "错误: 模型服务端未运行（端口8000未监听）"
    echo "请先启动模型服务端: bash scripts/start_server.sh"
    exit 1
fi
echo "✓ 模型服务端已就绪（端口8000监听中）"
echo ""

# 检查机械臂和相机
echo "检查机械臂和相机状态..."
if ! rosnode list 2>/dev/null | grep -q "piper"; then
    echo "警告: 未发现机械臂节点，请确保机械臂已使能"
fi

if ! rosnode list 2>/dev/null | grep -q "camera"; then
    echo "警告: 未发现相机节点，请确保相机已启动"
fi
echo ""

# 启动客户端
echo "启动模型客户端..."
echo "将在3秒后自动输入Enter键开始操作..."
echo ""

# 创建临时脚本来自动输入Enter
TEMP_SCRIPT=$(mktemp)
cat > "$TEMP_SCRIPT" << 'EOF'
#!/bin/bash
cd /home/agilex/wangyang/code/aloha-devel/openpi
source /home/agilex/miniconda3/etc/profile.d/conda.sh
conda activate aloha

# 等待3秒后自动输入Enter
sleep 3
echo "按Enter开始操作..."
echo -e "\n" | python inference_pi0_fix.py --publish_rate 30 --pos_lookahead_step 30
EOF

chmod +x "$TEMP_SCRIPT"

# 在前台运行，但可以捕获输出
echo "客户端启动中..."
echo "日志输出:"
echo "----------------------------------------"

# 运行客户端并捕获输出
"$TEMP_SCRIPT" 2>&1 | tee client_autoenter.log &

CLIENT_PID=$!
echo "客户端进程PID: $CLIENT_PID"
echo "日志文件: client_autoenter.log"

# 等待几秒检查进程状态
sleep 5
echo ""
echo "检查客户端状态:"
if ps -p $CLIENT_PID > /dev/null 2>&1; then
    echo "✓ 客户端正在运行 (PID: $CLIENT_PID)"
    echo ""
    echo "操作说明:"
    echo "1. 客户端已自动输入Enter键"
    echo "2. 机械臂正在执行操作"
    echo "3. 查看实时日志: tail -f client_autoenter.log"
    echo "4. 停止客户端: kill $CLIENT_PID 或 Ctrl+C"
else
    echo "✗ 客户端可能已退出，请检查日志"
    echo "查看日志: tail -20 client_autoenter.log"
fi

# 清理临时脚本
rm -f "$TEMP_SCRIPT"

echo ""
echo "=== 启动完成 ==="
echo "客户端已启动，机械臂开始操作..."