bash $HOME/cobot_magic/Piper_ros_private-ros-noetic-interrupt/can_config-4arms.sh
source /home/agilex/miniconda3/etc/profile.d/conda.sh
conda deactivate
conda activate aloha
roslaunch piper start_ms_piper.launch mode:=1 auto_enable:=true