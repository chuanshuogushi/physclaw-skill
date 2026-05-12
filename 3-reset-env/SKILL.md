---
name: 3-reset-env
description: 完成一次环境复位。当用户提到"执行一次复位"、"reset once"、"下一轮前复位"时触发。
---

# 3-reset-env
## Workflow
1. read `~/.openclaw/workspace/skills/self-learning/analyze_result.yaml`，获取reset_command, reset_success_criteria, prompt_for_judging_reset
2. 执行复位动作：按照reset_command执行shell命令进行环境复位。sleep 10s等待动作完成和环境稳定。
3. 结果判定：Use exec `~/.openclaw/workspace/skills/understand-three-view-images/scripts/auto_understand_images.sh --prompt <prompt_for_judging_collect>`理解当前场景，根据reset_success_criteria判断是否完成采集。
4. 如果复位失败，再次从步骤2开始尝试。如果reset_attempts超过3次仍未成功，则向用户请求人工介入。
5. 如果复位成功，在采集日志末尾记录以下字段：
```text
reset_result: success | failed
reset_attempts: <本次复位尝试次数>
```

## 文件结构
采集日志：`/home/user/.openclaw/workspace/skills/self-learning/collect_log.yaml`