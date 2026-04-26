---
name: understand-three-view-images
description: 理解三个相机RGB图像的技能。当提到“理解图像”、“理解环境”时触发
---

# understand-three-view-images 理解三个视角的RGB图像

本技能用于理解机器人三个视角的RGB图像。camera_f、camera_l、camera_r分别对应head camera, left wrist camera, right wrist camera.

## 功能说明
先检验相机节点，再捕捉图像，再读取图像内容进行理解，最后删除图像文件。


## 使用方法

1. 相机节点
查看相机节点是否在运行: `source /opt/ros/noetic/setup.bash; source /home/user/cobot_magic/Piper_ros_private-ros-noetic/devel/setup.bash; rosnode list | grep -q realsense2_camera && echo "✅ 相机节点正在运行" || echo "❌ 未运行"`。
若未运行，执行`bash ~/.openclaw/workspace/skills/0-init-robot/scripts/init_camera.sh`启动相机节点。若已运行，则继续下一步。

2. 存储图像
```bash
source /opt/ros/noetic/setup.bash; source /home/user/cobot_magic/Piper_ros_private-ros-noetic/devel/setup.bash; 
source /home/user/miniconda3/etc/profile.d/conda.sh
conda activate aloha
cd ~/.openclaw/workspace/skills/understand-three-view-images/scripts
python3 capture_three_view_images.py
```
3. 理解图像
三个相机的RGB图像保存为JPEG格式：
   - head camera：`front_view.jpg`
   - left wrist camera：`left_view.jpg`
   - right wrist camera：`right_view.jpg`
使用`read`工具读取三个图像内容，根据要求返回图像理解结果。

4. 删除图像
最后使用下列命令删除保存的图像文件
```bash
rm -r /home/user/.openclaw/workspace/skills/understand-three-view-images/tmp/
```
5. 关闭tmux
```bash
tmux kill-session -t camera
```

## 文件结构

```
understand-three-view-images/
├── SKILL.md           # 技能说明文件（本文件）
└── scripts
     └──capture_three_view_images.py  # 主脚本
```

## 注意事项
1. 保存的图像会覆盖之前的同名文件
2. 必须使用支持图像输入的多模态模型