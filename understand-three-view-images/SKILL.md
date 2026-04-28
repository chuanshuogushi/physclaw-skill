---
name: understand-three-view-images
description: 理解三个相机RGB图像的技能。当提到“理解图像”、“理解环境”时触发
---

# understand-three-view-images

本技能用于理解机器人头部、左臂和右臂相机的图像。技能会自动捕捉三个视角的图像，并使用多模态模型进行理解，最后返回环境理解结果。

## Capabilities
- 理解三视角图像内容，提供当前环境理解结果

## Workflow
使用 `scripts/auto_understand_images.sh --prompt "请描述当前桌面上的情况"` 获取当前环境的理解结果。脚本会自动捕捉三个视角的图像，并调用理解脚本进行处理。

## 文件结构
```
understand-three-view-images/
├── SKILL.md           # 技能说明文件（本文件）
└── scripts
     └──auto_understand_images.sh  # 主脚本
```

## Resources
- `scripts/auto_understand_images.sh`：捕捉三视角图像并完成理解，需要传入参数`--prompt`作为提示词