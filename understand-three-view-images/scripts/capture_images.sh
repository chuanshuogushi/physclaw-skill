source /opt/ros/noetic/setup.bash; source ~/cobot_magic/Piper_ros_private-ros-noetic/devel/setup.bash; source ~/miniconda3/etc/profile.d/conda.sh; conda activate aloha
cd ~/.openclaw/workspace/skills/understand-three-view-images/scripts
python3 capture_three_view_images.py