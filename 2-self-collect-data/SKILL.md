---
name: 2-self-collect-data
description: 完成一次单条数据采集。当用户提到"执行一次自采集"、"self collect one"、"自采集下一条"时触发。
---

# 2-self-collect-data
## Workflow
1. 阅读`~/.openclaw/workspace/skills/self-learning/analyze_result.yaml`，获取collection_command, collect_success_criteria, prompt_for_judging_collect.
2. 执行动作规划：按照collection_command执行shell命令进行采集。sleep 10s等待动作完成和环境稳定。
3. 结果判定：使用`/home/user/.openclaw/workspace/skills/understand-three-view-images/scripts/auto_understand_images.sh --prompt <prompt_for_judging_collect>`理解当前场景，根据collect_success_criteria判断是否完成采集。
4. 如果采集失败，再次从步骤3开始尝试。如果collect_attempts超过3次仍未成功，则向用户请求人工介入。
5. 如果采集成功，在采集日志末尾记录以下字段：
```text
episode_idx: <数据序号>
phase: collect
current_collect_count: <目前成功采集的条数>
collect_result: success | failed
collect_attempts: <本次采集尝试次数>
```

## 文件结构
采集日志：`/home/user/.openclaw/workspace/skills/self-learning/collect_log.yaml`
