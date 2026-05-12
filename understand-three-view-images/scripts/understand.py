import argparse
import base64
import os
from openai import OpenAI

# ==========================================
# 请在这里填入你的 API KEY
API_KEY = "5ab579bc-fd09-491d-9704-14fc8ffd7a79"
# 如果使用的是国内的中转API，可以将下面改为相应的 Base URL
BASE_URL = "https://ark.cn-beijing.volces.com/api/v3" 
# ==========================================

client = OpenAI(
    api_key=API_KEY,
    base_url=BASE_URL,
)

def encode_image(image_path):
    """将输入的本地图片转换为Base64编码"""
    with open(image_path, "rb") as image_file:
        return base64.b64encode(image_file.read()).decode('utf-8')

def analyze_images(image_paths, prompt):
    """调用 OpenAI 视觉模型对多张图片进行分析"""
    content_list = [
        {
            "type": "text",
            "text": prompt
        }
    ]
    
    # 遍历添加所有图片
    for image_path in image_paths:
        base64_image = encode_image(image_path)
        content_list.append({
            "type": "image_url",
            "image_url": {
                "url": f"data:image/jpeg;base64,{base64_image}"
            }
        })

    # 构造发送给模型的请求
    response = client.chat.completions.create(
        model="doubao-seed-1-8-251228",
        messages=[
            {
                "role": "user",
                "content": content_list
            }
        ],
        max_tokens=1024,
    )
    
    return response.choices[0].message.content

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Analyze multiple images with a prompt")
    parser.add_argument(
        "--prompt",
        type=str,
        default="",
        help="Prompt text for the model (optional)",
    )
    args = parser.parse_args()

    # 替换为你实际想要测试的多张图片路径
    # IMAGE_PATHS = [
    #     "/home/user/.openclaw/workspace/skills/understand-three-view-images/tmp/front_view.jpg",
    #     "/home/user/.openclaw/workspace/skills/understand-three-view-images/tmp/left_view.jpg",
    #     "/home/user/.openclaw/workspace/skills/understand-three-view-images/tmp/right_view.jpg",
    # ]
    # # 你想对图片说的话（提问）
    # System_prompt = "3张图像为机器人的头部相机以及左右臂相机同一时刻拍摄的图像，请综合这几张图片的内容回答："
    
    IMAGE_PATHS = [
        "/home/user/.openclaw/workspace/skills/understand-three-view-images/tmp/front_view.jpg",
    ]
    System_prompt = "图像为机器人身上相机拍摄的，请综合图片的内容简单回答："
    
    User_prompt = "桌子上有什么？"
    if args.prompt.strip():
        User_prompt = args.prompt.strip()
    PROMPT = System_prompt + User_prompt
    
    if API_KEY == "YOUR_API_KEY_HERE":
        print("注意: 请先在代码中填入你的 API_KEY。")
    else:
        # 检查所有文件是否存在
        missing_files = [p for p in IMAGE_PATHS if not os.path.exists(p)]
        if missing_files:
            print(f"错误: 找不到以下图片文件 {missing_files}，请修改路径后再试。")
        else:
            print(f"正在请求大模型 (共 {len(IMAGE_PATHS)} 张图片)，请稍候...\n")
            try:
                answer = analyze_images(IMAGE_PATHS, PROMPT)
                # print("======== 模型回答 ========")
                print(answer)
            except Exception as e:
                print(f"请求失败，错误信息: {e}")
