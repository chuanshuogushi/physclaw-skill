#!/usr/bin/env bash
# BJ-005 ppa client 启动脚本
# 仅包含：step7 中的 ppa_client
# 依赖 infra 已启动（VLA:8000, local gateway:11080, ws_tunnel）
set -eo pipefail

BRIDGE_DIR="/home/user/users/fenglv/bridge_clients_for_openclaw"
VLA_CODE="/home/user/yifan.li/giga_brain_0_v0.1.1"
CONDA_CLIENT="aloha"
GIGA_IP="101.126.29.229"
TMP="/tmp/bridge"

conda deactivate 2>/dev/null || true

log_info() { printf '\033[1;34m[INFO]\033[0m  %s\n' "$*"; }
log_ok()   { printf '\033[1;32m[ OK ]\033[0m  %s\n' "$*"; }
log_warn() { printf '\033[1;33m[WARN]\033[0m  %s\n' "$*"; }

# ── Step 1: 停旧 ppa_client ───────────────────────────────────────────────
log_info "[1/2] Stopping old ppa_client process..."
pidf="${TMP}_client_ppa.pid"
[ -f "$pidf" ] && { pid=$(cat "$pidf"); kill -0 "$pid" 2>/dev/null && { kill "$pid" 2>/dev/null || kill -9 "$pid" 2>/dev/null || true; }; rm -f "$pidf" 2>/dev/null || true; }
pkill -f 'ppa_client.py' 2>/dev/null || true
rm -f /tmp/bridge_active_task_* /tmp/bridge_active_client 2>/dev/null || true
sleep 2

# ── Step 2: 启动 ppa_client ───────────────────────────────────────────────
log_info "[2/2] Starting ppa_client..."
source /home/user/miniconda3/etc/profile.d/conda.sh
conda activate ${CONDA_CLIENT}
source /opt/ros/noetic/setup.bash
source /home/user/cobot_magic/camera_ws/devel/setup.bash 2>/dev/null || true
export PYTHONPATH=${BRIDGE_DIR}:${VLA_CODE}/packages/openpi-client/src:${PYTHONPATH:-}
export PYTHONUNBUFFERED=1
cd ${BRIDGE_DIR}

ss -tln 2>/dev/null | grep -q ':8000 ' \
    && log_ok "  VLA :8000 detected" || log_warn "  VLA :8000 not detected"

curl -s --max-time 3 http://localhost:11080/api/health 2>/dev/null | grep -q ok \
    && log_ok "  gateway :11080 healthy" || log_warn "  gateway :11080 not responding"

nohup python -u ppa_client.py \
    --tracking_server_url http://${GIGA_IP}:11087 \
    --web_server_url http://localhost:11080 \
    --vla_server_port 8000 \
    --task_filter pick_and_place,pick_and_place_table \
    --publish_rate 30 \
    --chunk_size 50 \
    --done_timeout 6 \
    --done_joint_threshold 0.5 \
    < /dev/null > ${TMP}_client_ppa.log 2>&1 &
echo $! > ${TMP}_client_ppa.pid
log_ok "  ppa client pid=$(cat ${TMP}_client_ppa.pid)"

echo "  PPA log:      tail -f ${TMP}_client_ppa.log"
echo "  Status:       bash status.sh"
log_ok "ppa_client started."

