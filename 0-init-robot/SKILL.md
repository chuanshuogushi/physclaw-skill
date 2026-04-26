---
name: 0-init-robot
description: 初始化机器人，可以启动相机与使能机械臂。当提到"初始化机械臂"、"init robot"、"启动相机并使能机械臂"、"采集前准备"、"推理前准备"时触发。
---

# 机器人初始化

本技能包括3个机器人初始化脚本：
1. 关闭所有ros节点
2. 启动相机
3. 使能机械臂

- 按需选择指令进行，不要进行任何检查，不要思考，回答简洁。

1) 关闭所有ros节点
```bash
bash ~/kill_ros.sh
```

2) 启动相机
```bash
bash scripts/init_camera.sh
```

3) 使能机械臂
分为两种模式：

- 人工控制模式:用于人工采集数据
```bash
bash scripts/arm_manual.sh
```

- 模型控制模式:用于模型推理、模型自采集数据
```bash
bash scripts/arm_model.sh
```
