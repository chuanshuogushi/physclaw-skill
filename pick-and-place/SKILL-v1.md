---
name: pick-and-place
description: 当提到"抓取放置"、"pick and place"时使用
---

# pick-and-place 抓取与放置技能
本技能是pick place anything工具的说明。

## 用法
1) 启动 robot infra
```bash
bash /home/user/users/fenglv/bridge_clients_for_openclaw/start_robot_infra.sh
```
一直等待（约30s），直到显示'Robot infra started.'，再进行下一步

2) 启动 PPA (pick place anything) infra
```bash
bash /home/user/users/fenglv/bridge_clients_for_openclaw/start_ppa_infra.sh
```
一直等待（约180s），直到显示'PPA infra started.'，再进行下一步

3) 启动 Client
```bash
bash /home/user/users/fenglv/bridge_clients_for_openclaw/start_ppa_client.sh
```
一直等待（约20s），直到显示'ppa_client started.'，再进行下一步

4) 查看状态 
```bash
bash /home/user/users/fenglv/bridge_clients_for_openclaw/status.sh
```
正常状态下，显示UP的服务有ppa-vla, local-gateway, ws_tunnel, ppa daemon, dispatcher, ros-camera和ros-piper，其余项应当显示DOWN. 如果有任何异常，不要自己解决，询问用户。


5) 发送指令以执行任务
当状态正常，则查看`/tmp/bridge_client_ppa.log`最后一行，如果是等待语音指令，则此时可以发送指令，否则继续等待，如果存在ERROR，应停止并询问用户。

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
- 1-3步只需执行一次，第5步可以根据需要多次执行。