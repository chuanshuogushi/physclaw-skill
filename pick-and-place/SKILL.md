---
name: pick-and-place
description: 当提到"抓取放置"、"pick and place"时使用
---

# pick-and-place 抓取与放置技能
本技能是pick place anything工具的说明。

## Workflow

通过如下指令发送控制任务，注意只支持一次pick and place一个物体，所以指令格式必须符合'把A放到B里'或者'把A拿出来放到桌上'的格式，如果有多个物体需要操作，则应当多次发送指令。
```bash
curl --noproxy '*' -sk -X POST https://101.126.29.229:11085/api/command \
    -H 'Content-Type: application/json' \
    -d '{"robot_id": "piper-bj005", "text": "把香蕉放到篮子里"}'

curl --noproxy '*' -sk -X POST https://101.126.29.229:11085/api/command \
    -H 'Content-Type: application/json' \
    -d '{"robot_id": "piper-bj005", "text": "把香蕉拿出来放到桌上"}'
```

## 文件结构

```
pick-and-place/
├── SKILL.md           # 技能说明文件（本文件）
└── scripts
        ├── start_ppa_infra.sh  # 启动PPA infra的脚本
        ├── start_ppa_client.sh # 启动PPA client的脚本
        ├── status.sh           # 查看状态的脚本
        └── stop.sh             # 停止PPA相关进程的脚本
```

## 常见问题
- 禁止随意写新文件和修改文件。不要过度思考，简单回复。
- 查看robot_id: curl --noproxy '*' -sk https://101.126.29.229:11085/api/robots
- 一旦有任何报错，先不要自己解决，先问用户并给出报错信息。