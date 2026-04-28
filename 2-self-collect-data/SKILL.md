---
name: 2-self-collect-data
description: 完成一次单条数据采集。当用户提到"执行一次自采集"、"self collect one"、"自采集下一条"时触发。
---

# 2-self-collect-data
## Workflow
1. 阅读`~/.openclaw/workspace/skills/self-learning/analyze_result.yaml`，获取collection_plan和success_criteria。
2. 执行动作规划：按照collection_plan调用对应技能进行采集。
3. 结果判定：使用技能`understand-three-view-images` 理解当前场景，根据succecss_criteria判断是否完成采集。
4. 更新采集日志：每轮单条任务（不论成败）完毕后，需记录以下字段：
```text
episode_idx: <本次采集的序号>
current_collect_count: <目前成功采集的条数>
collect_result: success | failed
need_reset: true | false
need_next_collect: true | false
note: <任意异常细节、原因或成功说明>
```
5. 根据判定结果更新采集计数，并输出本轮采集的结果统计信息。

## 文件结构

采集日志：`/home/user/.openclaw/workspace/skills/2-self-collect-data/collect_log.yaml`

字段补充说明：
- `need_reset=true`：采集成功而且还需要下一条时（`new_collect_count < target`）。
- `need_next_collect=true`：当尚未达到全量目标、必须继续。


