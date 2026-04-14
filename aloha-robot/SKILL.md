---
name: aloha-robot
description: 机器人操作助手，用于控制ALOHA机器人系统。当用户提到"使能机械臂"、"启动相机"、"模型Server端启动"、"模型Client端启动"、"启动客户端"、"机械臂操作"时触发。
compatibility: ROS Noetic, Ubuntu 20.04, conda环境: aloha
metadata:
  version: "1.2"
  requires:
    os: [ubuntu-20.04]
    bins: [roslaunch, conda, bash]
---

# aloha-robot 机器人操作助手

本技能提供ALOHA机器人系统的4个核心功能。**重要**：机械臂、相机、模型服务端只需启动一次，客户端每次任务时启动。

## 核心功能

### 1. 使能机械臂
**功能**: 配置CAN总线并启动机械臂控制节点
**脚本**: `scripts/can.sh`
**后台运行**: `nohup bash scripts/can.sh > can.log 2>&1 &`
**检查状态**: 
- `ps aux | grep "can.sh" | grep -v grep`
- `grep "使能状态" can.log` - 看到"True"表示成功
**重要提示**:
- 需要sudo权限，密码为"agx"
- 成功标志：日志中出现"使能状态: True"
- 如果看到"使能状态: False"，需要检查CAN设备连接

### 2. 启动相机
**功能**: 启动RealSense相机节点
**脚本**: `scripts/start_camera.sh`
**后台运行**: `nohup bash scripts/start_camera.sh > camera.log 2>&1 &`
**检查状态**: 
- `ps aux | grep "start_camera.sh" | grep -v grep`
- `rosnode list | grep camera` - 应有多个相机节点

### 3. 加载模型Server端
**功能**: 启动策略推理服务器
**脚本**: `scripts/start_server.sh`
**后台运行**: `nohup bash scripts/start_server.sh > server.log 2>&1 &`
**检查状态**:
- `ps aux | grep "serve_policy.py" | grep -v grep`
- `netstat -tlnp | grep ":8000"` - 端口8000应被监听
**注意**: 首次启动需要加载模型参数，可能需要1-2分钟

### 4. 加载模型Client端
**功能**: 启动客户端进行模型推理
**脚本**: `scripts/start_client.sh`
**重要**: 客户端需要在前台运行才能接收Enter键
**正确启动方法**:
```bash
# 方法1：使用自动输入Enter的脚本
bash scripts/start_client_autoenter.sh

# 方法2：手动启动（需要按Enter）
cd /home/agilex/wangyang/code/aloha-devel/openpi
source /home/agilex/miniconda3/etc/profile.d/conda.sh
conda activate aloha
python inference_pi0_fix.py --publish_rate 30 --pos_lookahead_step 30
# 启动后按Enter键开始操作
```
**检查状态**:
- `ps aux | grep "inference_pi0_fix.py" | grep -v grep`
- 查看日志中是否有动作输出：`grep "left_action\|right_action" client.log`

## 标准操作流程

### 一次性启动（只需一次）：
```bash
# 1. 使能机械臂
nohup bash scripts/can.sh > can.log 2>&1 &
# 等待出现"使能状态: True"

# 2. 启动相机
nohup bash scripts/start_camera.sh > camera.log 2>&1 &

# 3. 加载模型服务端
nohup bash scripts/start_server.sh > server.log 2>&1 &
# 等待端口8000监听
```

### 每次任务操作：
```bash
# 4. 启动客户端（自动输入Enter）
bash scripts/start_client_autoenter.sh

# 或手动启动客户端后按Enter
# 机械臂开始操作...
# 任务完成后按Ctrl+C停止客户端
```

## 使用示例

### 简单启动脚本
```bash
# 启动单个服务
bash scripts/start_simple.sh can
bash scripts/start_simple.sh camera
bash scripts/start_simple.sh server

# 启动客户端（特殊处理）
bash scripts/start_client_autoenter.sh
```

### 手动启动
```bash
# 使能机械臂（需要密码1）
nohup bash scripts/can.sh > can.log 2>&1 &
echo "机械臂使能已启动，查看can.log确认'使能状态: True'"

# 启动相机
nohup bash scripts/start_camera.sh > camera.log 2>&1 &
echo "相机已启动，日志: camera.log"

# 加载模型Server端
nohup bash scripts/start_server.sh > server.log 2>&1 &
echo "模型Server端已启动，等待端口8000监听"

# 加载模型Client端（需要特殊处理）
bash scripts/start_client_autoenter.sh
```

## 检查运行状态

### 简单状态检查
```bash
bash scripts/status_simple.sh
```

### 详细状态检查
```bash
# 检查机械臂
grep "使能状态" can.log
rosnode list | grep piper

# 检查相机
rosnode list | grep camera | wc -l

# 检查服务端
netstat -tlnp | grep ":8000"

# 检查客户端
ps aux | grep "inference_pi0_fix.py" | grep -v grep
grep "publish:" client.log 2>/dev/null | tail -1
```

### 查看日志文件
```bash
# 查看机械臂日志（确认True状态）
tail -f can.log | grep -A1 -B1 "使能状态"

# 查看客户端实时操作
tail -f client.log | grep -E "publish:|left_action|right_action"
```

## 停止服务

### 停止客户端（常用）
```bash
# 停止客户端（机械臂停止操作）
pkill -f "inference_pi0_fix.py"
pkill -f "start_client.sh"
```

### 停止所有服务（重启时使用）
```bash
bash scripts/stop_simple.sh all
```

### 手动停止
```bash
# 停止客户端
pkill -f "inference_pi0_fix.py"

# 停止其他服务
pkill -f "can.sh"
pkill -f "start_camera.sh"
pkill -f "start_server.sh"
```

## 故障排除

### 常见问题

1. **机械臂使能失败**
   - 症状：日志中显示"使能状态: False"
   - 解决：检查CAN设备连接，重新插拔USB线
   - 检查：`lsusb | grep candleLight` 和 `ip link show | grep can`

2. **客户端启动后立即退出**
   - 症状：出现"EOFError: EOF when reading a line"
   - 原因：客户端需要在前台接收Enter键
   - 解决：使用`start_client_autoenter.sh`或手动按Enter

3. **服务端启动慢**
   - 正常现象：首次启动需要加载模型参数（6GB+）
   - 检查：`tail -f server.log` 查看加载进度
   - 成功标志：出现"server listening on 0.0.0.0:8000"

4. **相机节点不存在**
   - 检查：`rosnode list | grep camera`
   - 解决：重新启动相机，检查RealSense相机连接

### 调试命令
```bash
# 检查所有进程
ps aux | grep -E "(can.sh|start_camera.sh|serve_policy.py|inference_pi0_fix.py)" | grep -v grep

# 检查ROS网络
rostopic list
rosnode list

# 检查硬件
lsusb | grep -i "realsense\|can"
ip link show | grep can
```

## 注意事项

1. **启动顺序**: 机械臂 → 相机 → 服务器 → 客户端
2. **一次性组件**: 机械臂、相机、服务端只需启动一次
3. **客户端特殊**: 需要在前台运行，按Enter开始操作
4. **密码**: 机械臂使能需要sudo密码"1"
5. **连接检查**: 
   - 机械臂：CAN设备连接
   - 相机：RealSense相机连接
   - 服务端：端口8000监听
   - 客户端：连接到localhost:8000
6. **资源占用**: 服务端加载需要大量内存（6GB+），客户端运行时需要GPU资源