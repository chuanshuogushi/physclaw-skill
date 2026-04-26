#!/usr/bin/env bash
# BJ-005: 停止所有 bridge 相关进程（保留 ROS 和 VLA，或全停）
# 用法:
#   bash stop.sh          # 全停（ROS + VLA + daemons + dispatcher）
#   bash stop.sh soft     # 只停 daemons + dispatcher + gateway + tunnel（保留 ROS + VLA）
TMP="/tmp/bridge"

log_info() { printf '\033[1;34m[INFO]\033[0m  %s\n' "$*"; }
log_ok()   { printf '\033[1;32m[ OK ]\033[0m  %s\n' "$*"; }

MODE="${1:-full}"
log_info "[BJ-005] Stopping (mode=$MODE)..."

# 停 daemons（总是停）
for name in client_ppa client_fold_shirt client_box_packing client_general dispatcher; do
    pidf="${TMP}_${name}.pid"
    if [ -f "$pidf" ]; then
        pid=$(cat "$pidf")
        if kill -0 "$pid" 2>/dev/null; then
            echo "  [stop] $name pid=$pid"
            kill "$pid" 2>/dev/null || kill -9 "$pid" 2>/dev/null || true
        fi
        rm -f "$pidf" 2>/dev/null || true
    fi
done

# 停 gateway + tunnel（总是停）
for name in local_gateway ws_tunnel; do
    pidf="${TMP}_${name}.pid"
    if [ -f "$pidf" ]; then
        pid=$(cat "$pidf")
        kill -0 "$pid" 2>/dev/null && { echo "  [stop] $name pid=$pid"; kill "$pid" 2>/dev/null || true; }
        rm -f "$pidf" 2>/dev/null || true
    fi
done

# 兜底 pkill
for pat in 'ppa_client.py' 'fold_shirt_client.py' 'box_packing_client.py' 'general_client.py' 'bridge_clients/dispatcher.py' 'ws_tunnel.py' 'bridge_voice_local/app.py'; do
    pkill -f "$pat" 2>/dev/null || true
done
sleep 2
for pat in 'ppa_client.py' 'fold_shirt_client.py' 'box_packing_client.py' 'general_client.py' 'bridge_clients/dispatcher.py'; do
    pkill -9 -f "$pat" 2>/dev/null || true
done
rm -f /tmp/bridge_active_task_* /tmp/bridge_active_client 2>/dev/null || true

if [ "$MODE" = "full" ]; then
    # 停 VLA servers
    for port in 8000 8001 8002 8003; do
        pidf="${TMP}_vla-${port}.pid"
        if [ -f "$pidf" ]; then
            pid=$(cat "$pidf")
            kill -0 "$pid" 2>/dev/null && { echo "  [stop] vla-$port pid=$pid"; kill "$pid" 2>/dev/null || true; }
            rm -f "$pidf" 2>/dev/null || true
        fi
    done
    # 停 ROS
    log_info "  Stopping ROS..."
    bash ~/kill_ros.sh 2>/dev/null || true
    pkill -f roslaunch 2>/dev/null || true
    pkill -f rosmaster 2>/dev/null || true
    rm -f /tmp/bridge_vla_mode 2>/dev/null || true
fi

log_ok "[BJ-005] Stopped (mode=$MODE)."
