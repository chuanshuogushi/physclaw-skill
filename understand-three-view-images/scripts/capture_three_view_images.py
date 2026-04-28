#!/usr/bin/env python3
# -*- coding: UTF-8 -*-
"""
capture_three_view_images.py
专门用于获取3视角RGB图像的脚本
参考自 /home/user/cobot_magic/collect_data/collect_data.py
"""

import rospy
import cv2
import os
import time
from sensor_msgs.msg import Image
from cv_bridge import CvBridge
from collections import deque


class ThreeViewImageCapture:
    def __init__(self):
        self.bridge = CvBridge()
        
        # 图像队列
        self.img_front_deque = deque(maxlen=10)
        self.img_left_deque = deque(maxlen=10)
        self.img_right_deque = deque(maxlen=10)
        
        # 图像话题
        self.front_topic = '/camera_f/color/image_raw'
        self.left_topic = '/camera_l/color/image_raw'
        self.right_topic = '/camera_r/color/image_raw'
        
        # 初始化ROS节点
        rospy.init_node('three_view_capture', anonymous=True)
        
        # 订阅图像话题
        rospy.Subscriber(self.front_topic, Image, self.img_front_callback, queue_size=10)
        rospy.Subscriber(self.left_topic, Image, self.img_left_callback, queue_size=10)
        rospy.Subscriber(self.right_topic, Image, self.img_right_callback, queue_size=10)
        
        # print(f"订阅话题:")
        # print(f"  前视角: {self.front_topic}")
        # print(f"  左视角: {self.left_topic}")
        # print(f"  右视角: {self.right_topic}")
        # print("等待图像数据...")
    
    def img_front_callback(self, msg):
        """前视角相机回调函数"""
        if len(self.img_front_deque) >= 10:
            self.img_front_deque.popleft()
        self.img_front_deque.append(msg)
    
    def img_left_callback(self, msg):
        """左视角相机回调函数"""
        if len(self.img_left_deque) >= 10:
            self.img_left_deque.popleft()
        self.img_left_deque.append(msg)
    
    def img_right_callback(self, msg):
        """右视角相机回调函数"""
        if len(self.img_right_deque) >= 10:
            self.img_right_deque.popleft()
        self.img_right_deque.append(msg)
    
    def get_synchronized_frames(self):
        """获取同步的三个视角图像"""
        # 检查是否有足够的数据
        if len(self.img_front_deque) == 0 or len(self.img_left_deque) == 0 or len(self.img_right_deque) == 0:
            return None
        
        # 获取最新的时间戳
        front_time = self.img_front_deque[-1].header.stamp.to_sec()
        left_time = self.img_left_deque[-1].header.stamp.to_sec()
        right_time = self.img_right_deque[-1].header.stamp.to_sec()
        
        # 检查时间戳是否足够接近（0.1秒内）
        max_time_diff = max(abs(front_time - left_time), 
                           abs(front_time - right_time), 
                           abs(left_time - right_time))
        
        if max_time_diff > 0.1:  # 100ms内认为同步
            print(f"图像未同步: 时间差 {max_time_diff:.3f} 秒")
            return None
        
        # 获取图像
        front_msg = self.img_front_deque[-1]
        left_msg = self.img_left_deque[-1]
        right_msg = self.img_right_deque[-1]
        
        # 转换为OpenCV格式
        try:
            front_img = self.bridge.imgmsg_to_cv2(front_msg, 'bgr8')
            left_img = self.bridge.imgmsg_to_cv2(left_msg, 'bgr8')
            right_img = self.bridge.imgmsg_to_cv2(right_msg, 'bgr8')
        except Exception as e:
            print(f"图像转换失败: {e}")
            return None
        
        return front_img, left_img, right_img
    
    def save_images(self, front_img, left_img, right_img, output_dir='.'):
        """保存三个视角的图像"""
        # 确保输出目录存在
        os.makedirs(output_dir, exist_ok=True)
        
        # 保存图像
        front_path = os.path.join(output_dir, 'front_view.jpg')
        left_path = os.path.join(output_dir, 'left_view.jpg')
        right_path = os.path.join(output_dir, 'right_view.jpg')
        
        cv2.imwrite(front_path, front_img)
        cv2.imwrite(left_path, left_img)
        cv2.imwrite(right_path, right_img)
        
        print(f"图像已保存:")
        print(f"  前视角: {front_path}")
        print(f"  左视角: {left_path}")
        print(f"  右视角: {right_path}")
        
        return front_path, left_path, right_path
    
    def capture_once(self, output_dir='.'):
        """捕获一次三个视角的图像"""
        print("开始捕获三个视角图像...")
        
        # 等待图像数据
        for i in range(50):  # 最多等待5秒
            frames = self.get_synchronized_frames()
            if frames is not None:
                front_img, left_img, right_img = frames
                # print(f"成功获取同步图像 (第{i+1}次尝试)")
                # print(f"  前视角尺寸: {front_img.shape}")
                # print(f"  左视角尺寸: {left_img.shape}")
                # print(f"  右视角尺寸: {right_img.shape}")
                
                # 保存图像
                return self.save_images(front_img, left_img, right_img, output_dir)
            
            rospy.sleep(0.1)  # 等待0.1秒
        
        print("无法获取同步的图像数据")
        return None
    
    def run(self, output_dir='.'):
        """主运行函数"""
        try:
            # 捕获一次图像
            result = self.capture_once(output_dir)
            
            if result:
                # print("\n捕获完成！")
                return True
            else:
                print("\n捕获失败！")
                return False
                
        except rospy.ROSInterruptException:
            print("ROS中断")
            return False
        except Exception as e:
            print(f"捕获过程中发生错误: {e}")
            return False


def main():
    """主函数"""
    # 设置输出目录
    output_dir = os.path.join(os.path.expanduser('~'), '.openclaw', 'workspace', 'skills', 'understand-three-view-images', 'tmp')
    
    # print("=" * 60)
    # print("三视角RGB图像捕获工具")
    # print("=" * 60)
    
    # 创建捕获器
    capture = ThreeViewImageCapture()
    
    # 捕获图像
    success = capture.run(output_dir)
    
    if success:
        pass
        # print("\n✅ 图像捕获成功！")
        # print(f"图像保存在: {output_dir}")
    else:
        print("\n❌ 图像捕获失败！")
        print("请检查:")
        print("  1. ROS环境是否已设置 (source /opt/ros/noetic/setup.bash)")
        print("  2. 相机节点是否已启动 (roslaunch realsense2_camera multi_camera.launch)")
        print("  3. 相机话题是否正确发布")
    
    return 0 if success else 1


if __name__ == '__main__':
    exit(main())