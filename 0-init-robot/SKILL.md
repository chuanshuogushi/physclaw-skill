---
name: 0-init-robot
description: 初始化ALOHA机器人，仅负责启动相机与使能机械臂。当用户提到"初始化机械臂"、"init robot"、"启动相机并使能机械臂"、"采集前准备"、"推理前准备"时触发。
compatibility: ROS Noetic, Ubuntu 20.04, conda环境: aloha
metadata:
  version: "1.0"
  requires:
      os: [ubuntu-20.04]
      bins: [roslaunch, conda, bash]
---

# init_robot 机器人初始化技能

本技能需要按顺序做3件事：
1. 关闭所有ros节点
2. 启动相机
3. 使能机械臂

- 只需要执行指令，不要进行任何检查，不要思考，回答尽可能简洁。

1) 关闭所有ros节点
```bash
bash ~/kill_ros.sh
```

2) 启动相机

执行命令：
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
