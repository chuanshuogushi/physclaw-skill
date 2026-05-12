#!/usr/bin/env python3
# -*- coding: UTF-8 -*-
"""
capture_one_view_image.py
专门用于获取front view RGB图像的脚本
参考自 capture_three_view_images.py
"""

import rospy
import cv2
import os
from sensor_msgs.msg import Image
from cv_bridge import CvBridge
from collections import deque


class OneViewImageCapture:
    def __init__(self):
        self.bridge = CvBridge()

        # 图像队列
        self.img_front_deque = deque(maxlen=10)

        # 图像话题
        self.front_topic = '/camera_f/color/image_raw'

        # 初始化ROS节点
        rospy.init_node('one_view_capture', anonymous=True)

        # 订阅图像话题
        rospy.Subscriber(self.front_topic, Image, self.img_front_callback, queue_size=10)

    def img_front_callback(self, msg):
        """前视角相机回调函数"""
        if len(self.img_front_deque) >= 10:
            self.img_front_deque.popleft()
        self.img_front_deque.append(msg)

    def get_latest_frame(self):
        """获取最新的front view图像"""
        if len(self.img_front_deque) == 0:
            return None

        front_msg = self.img_front_deque[-1]

        # 转换为OpenCV格式
        try:
            front_img = self.bridge.imgmsg_to_cv2(front_msg, 'bgr8')
        except Exception as e:
            print(f"图像转换失败: {e}")
            return None

        return front_img

    def save_image(self, front_img, output_dir='.'):
        """保存front view图像"""
        os.makedirs(output_dir, exist_ok=True)

        front_path = os.path.join(output_dir, 'front_view.jpg')
        cv2.imwrite(front_path, front_img)

        print("图像已保存:")
        print(f"  前视角: {front_path}")

        return front_path

    def capture_once(self, output_dir='.'):
        """捕获一次front view图像"""
        print("开始捕获front view图像...")

        try:
            msg = rospy.wait_for_message(self.front_topic, Image, timeout=2.0)
        except rospy.ROSException:
            print("无法获取front view图像数据")
            return None

        try:
            front_img = self.bridge.imgmsg_to_cv2(msg, 'bgr8')
        except Exception as e:
            print(f"图像转换失败: {e}")
            return None

        return self.save_image(front_img, output_dir)

    def run(self, output_dir='.'):
        """主运行函数"""
        try:
            result = self.capture_once(output_dir)
            if result:
                return True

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
    output_dir = os.path.join(
        os.path.expanduser('~'),
        '.openclaw',
        'workspace',
        'skills',
        'understand-three-view-images',
        'tmp'
    )

    capture = OneViewImageCapture()

    success = capture.run(output_dir)

    if not success:
        print("\n❌ 图像捕获失败！")
        print("请检查:")
        print("  1. ROS环境是否已设置 (source /opt/ros/noetic/setup.bash)")
        print("  2. 相机节点是否已启动 (roslaunch realsense2_camera multi_camera.launch)")
        print("  3. 相机话题是否正确发布")

    return 0 if success else 1


if __name__ == '__main__':
    exit(main())
