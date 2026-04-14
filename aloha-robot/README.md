# aloha-robot 技能

ALOHA机器人系统操作助手，提供4个核心功能。

## 重要更新 (v1.2)

根据实际使用经验，增加了以下重要信息：

1. **机械臂使能确认**：需要检查日志中的"使能状态: True"
2. **客户端特殊处理**：需要在前台运行，按Enter键开始
3. **操作流程优化**：机械臂、相机、服务端一次性启动，客户端每次任务启动
4. **自动输入Enter脚本**：`start_client_autoenter.sh`

## 核心功能

1. **使能机械臂** - `scripts/can.sh` (需要sudo密码: 1)
2. **启动相机** - `scripts/start_camera.sh`
3. **加载模型Server端** - `scripts/start_server.sh`
4. **加载模型Client端** - `scripts/start_client_autoenter.sh` (推荐)

## 标准操作流程

### 一次性启动（只需一次）：
```bash
# 1. 使能机械臂
bash scripts/start_simple.sh can
# 检查确认: grep "使能状态: True" can.log

# 2. 启动相机
bash scripts/start_simple.sh camera

# 3. 加载模型服务端
bash scripts/start_simple.sh server
# 等待端口8000监听: netstat -tlnp | grep ":8000"
```

### 每次任务操作：
```bash
# 4. 启动客户端（自动输入Enter）
bash scripts/start_client_autoenter.sh
# 或: bash scripts/start_simple.sh client

# 机械臂开始操作...
# 任务完成后停止客户端
```

## 快速使用

### 检查当前状态
```bash
bash scripts/status_simple.sh
```

### 启动所有服务（一次性）
```bash
bash scripts/start_simple.sh can
bash scripts/start_simple.sh camera
bash scripts/start_simple.sh server
```

### 启动客户端（每次任务）
```bash
bash scripts/start_client_autoenter.sh
```

### 停止服务
```bash
# 停止客户端（常用）
pkill -f "inference_pi0_fix.py"

# 停止所有服务（重启时用）
bash scripts/stop_simple.sh all
```

## 关键检查点

### 机械臂使能成功标志
```bash
grep "使能状态: True" can.log
```

### 服务端就绪标志
```bash
netstat -tlnp | grep ":8000"
```

### 客户端运行状态
```bash
ps aux | grep "inference_pi0_fix.py" | grep -v grep
grep "publish:" client*.log | tail -1
```

## 故障排除

### 1. 机械臂使能失败
- 检查CAN设备：`lsusb | grep candleLight`
- 检查连接：`ip link show | grep can`
- 重新使能：`bash scripts/start_simple.sh can`

### 2. 客户端启动立即退出
- 症状：EOFError: EOF when reading a line
- 原因：需要在前台接收Enter键
- 解决：使用`start_client_autoenter.sh`

### 3. 服务端启动慢
- 正常：首次加载需要1-2分钟
- 检查：`tail -f server.log`
- 成功：出现"server listening on 0.0.0.0:8000"

## 环境要求
- Ubuntu 20.04
- ROS Noetic
- Conda环境: aloha
- Python 3.8+
- 足够内存（服务端需要6GB+）