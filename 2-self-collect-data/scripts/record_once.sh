#!/bin/bash

set -e

usage() {
	echo "Usage: $0 --dataset_dir <dir> --task_name <name> --episode_idx <idx> [--max_timesteps <n>]"
}

DATASET_DIR=""
TASK_NAME=""
EPISODE_IDX=""
MAX_TIMESTEPS="500"

while [[ $# -gt 0 ]]; do
	case "$1" in
		--dataset_dir)
			shift
			DATASET_DIR="$1"
			shift
			;;
		--task_name)
			shift
			TASK_NAME="$1"
			shift
			;;
		--episode_idx)
			shift
			EPISODE_IDX="$1"
			shift
			;;
		--max_timesteps)
			shift
			MAX_TIMESTEPS="$1"
			shift
			;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			echo "Unknown argument: $1"
			usage
			exit 1
			;;
	esac
done

if [[ -z "$DATASET_DIR" || -z "$TASK_NAME" || -z "$EPISODE_IDX" ]]; then
	echo "Missing required arguments."
	usage
	exit 1
fi

source /opt/ros/noetic/setup.bash
source ~/cobot_magic/Piper_ros_private-ros-noetic/devel/setup.bash
source ~/miniconda3/etc/profile.d/conda.sh
conda activate aloha

python ~/cobot_magic/collect_data/collect_data.py \
	--dataset_dir "$DATASET_DIR" \
	--task_name "$TASK_NAME" \
	--max_timesteps "$MAX_TIMESTEPS" \
	--episode_idx "$EPISODE_IDX"