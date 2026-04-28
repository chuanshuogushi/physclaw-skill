#!/bin/bash

# 1. 加载基础ROS环境用于检查节点
source /opt/ros/noetic/setup.bash
source ~/cobot_magic/Piper_ros_private-ros-noetic/devel/setup.bash

# 2. 记录初始状态；只有初始未运行时才临时拉起相机
started_camera=0
tmp_session="auto_camera_capture_$$"

cleanup() {
    if [[ "$started_camera" -eq 1 ]]; then
        tmux kill-session -t "$tmp_session" >/dev/null 2>&1 || true
        # echo "[cleanup] 已停止临时相机会话: $tmp_session"
        echo "[cleanup] 已停止临时相机会话。"
    fi
}

trap cleanup EXIT

if rosnode list 2>/dev/null | grep -q realsense2_camera; then
    echo "相机节点已在运行，保持当前状态。"
else
    echo "相机节点未运行，正在临时启动用于本次抓图。"
    tmux new-session -d -s "$tmp_session" 'source /opt/ros/noetic/setup.bash; source /home/user/cobot_magic/camera_ws/devel/setup.bash; source /home/user/miniconda3/etc/profile.d/conda.sh; conda activate aloha; roslaunch realsense2_camera multi_camera.launch; exec bash'
    started_camera=1

    ready=0
    for _ in {1..30}; do
        if rosnode list 2>/dev/null | grep -q realsense2_camera; then
            ready=1
            break
        fi
        sleep 1
    done

    if [[ "$ready" -ne 1 ]]; then
        echo "错误: 相机节点在 30 秒内未就绪，退出。"
        exit 1
    fi
    
    # 刚启动时，Realsense相机的自动白平衡(AWB)和自动曝光(AE)需要几秒钟时间收敛
    echo "⏳ 等待 3 秒让相机自动白平衡和自动曝光稳定..."
    sleep 3
fi

# 3. 捕捉图像
source /home/user/miniconda3/etc/profile.d/conda.sh
conda activate aloha
cd /home/user/.openclaw/workspace/skills/understand-three-view-images/scripts
python3 capture_three_view_images.py
echo "图像捕捉流程结束。"
