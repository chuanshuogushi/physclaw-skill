#!/usr/bin/env bash
# BJ-005: 检查所有服务状态
TMP="/tmp/bridge"

up()   { printf '  \033[1;32m[  UP  ]\033[0m  %s\n' "$*"; }
down() { printf '  \033[1;31m[ DOWN ]\033[0m  %s\n' "$*"; }

check_pid() {
    local label=$1 key=$2
    local pidf="${TMP}_${key}.pid"
    if [ -f "$pidf" ] && kill -0 "$(cat "$pidf")" 2>/dev/null; then
        up "$label (pid=$(cat "$pidf"))"
    else
        down "$label"
    fi
}
check_port() {
    local label=$1 port=$2
    ss -tln 2>/dev/null | grep -q ":${port} " && up "$label (:${port})" || down "$label (:${port})"
}
check_ros_topic() {
    local topic=$1
    source /opt/ros/noetic/setup.bash 2>/dev/null
    timeout 4 rostopic list 2>/dev/null | grep -q "$topic" && up "ROS $topic" || down "ROS $topic"
}

echo "=== BJ-005 service status $(date '+%H:%M:%S') ==="
echo "--- VLA servers ---"
check_port "ppa-vla" 8000
check_port "box-vla" 8002
echo "--- Voice channel ---"
check_port "local-gateway" 11080
check_pid  "ws_tunnel" ws_tunnel
echo "--- Task daemons ---"
check_pid "ppa daemon" client_ppa
check_pid "fold_shirt daemon" client_fold_shirt
check_pid "box_packing daemon" client_box_packing
check_pid "general daemon" client_general
echo "--- Dispatcher ---"
check_pid "dispatcher" dispatcher
echo "--- ROS ---"
check_pid "ros-camera" ros-camera
check_pid "ros-piper" ros-piper
echo ""
echo "  Logs: tail -f /tmp/bridge_<service>.log"
