#!/usr/bin/env python3
# -*- coding: UTF-8 -*-
"""
capture_and_understand_one_view.py
采集front view并直接发送给模型，不落盘
"""

import argparse
import base64
import cv2
import rospy
from sensor_msgs.msg import Image
from cv_bridge import CvBridge
from openai import OpenAI

# ==========================================
# 请在这里填入你的 API KEY
API_KEY = "5ab579bc-fd09-491d-9704-14fc8ffd7a79"
# 如果使用的是国内的中转API，可以将下面改为相应的 Base URL
BASE_URL = "https://ark.cn-beijing.volces.com/api/v3"
# ==========================================

FRONT_TOPIC = "/camera_f/color/image_raw"

client = OpenAI(
    api_key=API_KEY,
    base_url=BASE_URL,
)


def capture_front_image(timeout_s=2.0):
    """等待一帧front view图像并返回OpenCV图像"""
    bridge = CvBridge()
    try:
        msg = rospy.wait_for_message(FRONT_TOPIC, Image, timeout=timeout_s)
    except rospy.ROSException:
        print("无法获取front view图像数据")
        return None

    try:
        return bridge.imgmsg_to_cv2(msg, 'bgr8')
    except Exception as e:
        print(f"图像转换失败: {e}")
        return None


def encode_cv_image_to_base64(cv_img):
    """将OpenCV图像编码为JPEG并返回Base64字符串"""
    ok, buf = cv2.imencode('.jpg', cv_img)
    if not ok:
        print("图像编码失败")
        return None
    return base64.b64encode(buf.tobytes()).decode('utf-8')


def analyze_image(base64_image, prompt):
    """调用 OpenAI 视觉模型对图片进行分析"""
    content_list = [
        {
            "type": "text",
            "text": prompt,
        },
        {
            "type": "image_url",
            "image_url": {
                "url": f"data:image/jpeg;base64,{base64_image}",
            },
        },
    ]

    response = client.chat.completions.create(
        model="doubao-seed-1-8-251228",
        messages=[
            {
                "role": "user",
                "content": content_list,
            }
        ],
        max_tokens=1024,
    )

    return response.choices[0].message.content


def main():
    parser = argparse.ArgumentParser(description="Capture front view and analyze with a prompt")
    parser.add_argument(
        "--prompt",
        type=str,
        default="",
        help="Prompt text for the model (optional)",
    )
    parser.add_argument(
        "--timeout",
        type=float,
        default=2.0,
        help="Timeout seconds for waiting a frame",
    )
    args = parser.parse_args()

    rospy.init_node('capture_and_understand_one_view', anonymous=True)

    system_prompt = "图像为机器人身上相机拍摄的，请综合图片的内容简单回答："
    user_prompt = "桌子上有什么？"
    if args.prompt.strip():
        user_prompt = args.prompt.strip()
    prompt = system_prompt + user_prompt

    if API_KEY == "YOUR_API_KEY_HERE":
        print("注意: 请先在代码中填入你的 API_KEY。")
        return 1

    cv_img = capture_front_image(timeout_s=args.timeout)
    if cv_img is None:
        return 1

    base64_image = encode_cv_image_to_base64(cv_img)
    if base64_image is None:
        return 1

    print("正在请求大模型 (共 1 张图片)，请稍候...\n")
    try:
        answer = analyze_image(base64_image, prompt)
        print(answer)
        return 0
    except Exception as e:
        print(f"请求失败，错误信息: {e}")
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
