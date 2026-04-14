---
name: understand-three-view-images
description: 理解三个相机RGB图像的技能。当提到“理解图像”、“理解环境”时触发
metadata:
  {
    "openclaw":
      {
        "emoji": "📷",
        "requires": { "bins": ["python3", "roslaunch"] },
        "install": [],
      },
  }
---

# understand-three-view-images 理解三个视角的RGB图像

本技能用于理解机器人三个视角的RGB图像。camera_f、camera_l、camera_r分别对应head camera, left wrist camera, right wrist camera.

## 功能说明

1. 订阅三个相机的RGB图像话题：
   - 前视角相机：`/camera_f/color/image_raw`
   - 左视角相机：`/camera_l/color/image_raw`
   - 右视角相机：`/camera_r/color/image_raw`

2. 保存图像为JPEG格式：
   - head camera：`front_view.jpg`
   - left wrist camera：`left_view.jpg`
   - right wrist camera：`right_view.jpg`

## 使用方法

1. 相机节点
使用`rosnode list | grep -q realsense2_camera && echo "✅ 相机节点正在运行" || echo "❌ 未运行"`查看相机节点是否在运行。
若未运行，执行`bash ~/.openclaw/workspace/skills/0-init-robot/scripts/init_camera.sh`启动相机节点。

2. 存储图像
```bash
conda activate aloha
cd ~/.openclaw/workspace/skills/understand-three-view-images/scripts
python3 capture_three_view_images.py
```
3. 理解图像
使用`read`工具读取三个图像内容，根据要求返回图像理解结果。

4. 删除图像
最后使用下列命令删除保存的图像文件
```bash
rm -r /home/user/.openclaw/workspace/skills/understand-three-view-images/tmp/
```

## 文件结构

```
understand-three-view-images/
├── SKILL.md           # 技能说明文件（本文件）
└── capture_three_view_images.py  # 主脚本
```

## 注意事项

1. 保存的图像会覆盖之前的同名文件
2. 必须使用支持图像输入的多模态模型