#!/usr/bin/env bash
# BJ-005 ppa 基建启动脚本
# 包含：step1(仅工具进程), step5(VLA), step6(local gateway + ws_tunnel), step7(dispatcher)
# 不包含且不干预机器人基础内容（CAN/相机/机械臂）
set -eo pipefail

BRIDGE_DIR="/home/user/users/fenglv/bridge_clients_for_openclaw"
VOICE_LOCAL_DIR="/home/user/users/fenglv/bridge_voice_local"
VLA_CODE="/home/user/yifan.li/giga_brain_0_v0.1.1"
CONDA_VLA="openpi_copy"
CONDA_CLIENT="aloha"
PPA_CONFIG="pi05_wm_pick_place_anything_v6"
PPA_CKPT="/home/user/users/fenglv/checkpoint/pi05_wm_pick_place_anything_v6/40000"
GIGA_IP="101.126.29.229"
MEM_FRAC="0.85"
TMP="/tmp/bridge"

conda deactivate 2>/dev/null || true

log_info() { printf '\033[1;34m[INFO]\033[0m  %s\n' "$*"; }
log_ok()   { printf '\033[1;32m[ OK ]\033[0m  %s\n' "$*"; }
log_warn() { printf '\033[1;33m[WARN]\033[0m  %s\n' "$*"; }

# ── Step 1: 停旧工具进程（不包含机器人基础） ─────────────────────────────
log_info "[1/4] Stopping old PPA infra processes (tooling only)..."

for port in 8000 8001 8002 8003; do
    pidf="${TMP}_vla-${port}.pid"
    [ -f "$pidf" ] && { pid=$(cat "$pidf"); kill -0 "$pid" 2>/dev/null && kill "$pid" 2>/dev/null || true; rm -f "$pidf" 2>/dev/null || true; }
done

for name in dispatcher local_gateway ws_tunnel client_ppa; do
    pidf="${TMP}_${name}.pid"
    [ -f "$pidf" ] && { pid=$(cat "$pidf"); kill -0 "$pid" 2>/dev/null && { kill "$pid" 2>/dev/null || kill -9 "$pid" 2>/dev/null || true; }; rm -f "$pidf" 2>/dev/null || true; }
done

pkill -f 'dispatcher.py\|ws_tunnel.py\|bridge_voice_local/app.py\|ppa_client.py' 2>/dev/null || true
rm -f /tmp/bridge_active_task_* /tmp/bridge_active_client /tmp/bridge_vla_mode 2>/dev/null || true
sleep 2

# ── Step 5: VLA server (single mode, :8000) ───────────────────────────────
log_info "[2/4] Starting VLA server :8000 ($PPA_CONFIG)..."

if [ ! -d "$PPA_CKPT" ]; then
    log_warn "  Checkpoint not found: $PPA_CKPT"
    log_warn "  Run: bash download.sh  then restart"
    exit 1
fi

source /home/user/miniconda3/etc/profile.d/conda.sh
conda activate ${CONDA_VLA}
export PYTHONPATH=${VLA_CODE}/src/:${VLA_CODE}/packages/openpi-client/src/
export XLA_PYTHON_CLIENT_MEM_FRACTION=${MEM_FRAC}
export XLA_PYTHON_CLIENT_PREALLOCATE=true
export PYTHONUNBUFFERED=1
cd ${VLA_CODE}

nohup python scripts/serve_policy.py --env ALOHA --port 8000 policy:checkpoint \
    --policy.config ${PPA_CONFIG} \
    --policy.dir ${PPA_CKPT} \
    < /dev/null > ${TMP}_vla-8000.log 2>&1 &
echo $! > ${TMP}_vla-8000.pid

log_info "  waiting :8000 (up to 180s)..."
for i in $(seq 1 36); do
    ss -tln 2>/dev/null | grep -q ':8000 ' && { log_ok "  :8000 up after $((i*5))s"; break; }
    sleep 5
    [ "$i" = "36" ] && { log_warn "  :8000 not up after 180s"; exit 1; }
done

# ── Step 6: local mini-gateway + ws_tunnel ────────────────────────────────
log_info "[3/4] Starting local gateway + ws_tunnel..."
source /home/user/miniconda3/etc/profile.d/conda.sh
conda activate ${CONDA_CLIENT}
export NO_PROXY="*"
export PYTHONUNBUFFERED=1

cd ${VOICE_LOCAL_DIR}
nohup python -u app.py --port 11080 \
    < /dev/null > ${TMP}_local_gateway.log 2>&1 &
echo $! > ${TMP}_local_gateway.pid
sleep 2

curl -s --max-time 3 http://localhost:11080/api/health 2>/dev/null | grep -q ok \
    && log_ok "  gateway :11080 healthy" || log_warn "  gateway :11080 not responding yet"

cd ${BRIDGE_DIR}
nohup python -u ws_tunnel.py \
    --robot_id piper-bj005 \
    --central_url wss://${GIGA_IP}:11085 \
    --local_url http://localhost:11080 \
    < /dev/null > ${TMP}_ws_tunnel.log 2>&1 &
echo $! > ${TMP}_ws_tunnel.pid
sleep 2

# ── Step 7: dispatcher ─────────────────────────────────────────────────────
log_info "[4/4] Starting dispatcher..."
source /home/user/miniconda3/etc/profile.d/conda.sh
conda activate ${CONDA_CLIENT}
export PYTHONPATH=${BRIDGE_DIR}:${VLA_CODE}/packages/openpi-client/src:${PYTHONPATH:-}
export PYTHONUNBUFFERED=1
cd ${BRIDGE_DIR}

nohup python -u dispatcher.py \
    --clients_yaml ${BRIDGE_DIR}/clients.yaml \
    < /dev/null > ${TMP}_dispatcher.log 2>&1 &
echo $! > ${TMP}_dispatcher.pid
log_ok "  dispatcher pid=$(cat ${TMP}_dispatcher.pid)"

log_ok "[BJ-005] PPA infra started (robot base untouched)."
echo "  VLA log:      tail -f ${TMP}_vla-8000.log"
echo "  Tunnel log:   tail -f ${TMP}_ws_tunnel.log"
echo "  Dispatcher:   tail -f ${TMP}_dispatcher.log"
echo "  Status:       bash status.sh"
