---
name: 2-self-collect-data
description: 根据1-analyze-task的输出，完成一次单条数据采集。当用户提到"执行一次自采集"、"self collect one"、"自采集下一条"时触发。
compatibility: OpenClaw workspace
metadata:
  version: "2.1"
  depends_on_skills: [0-init-robot, 1-analyze-task, understand-three-view-images]
---

# 2-self-collect-data 单条采集执行与控制技能

目标：读取collection_plan和success_criteria，作为流程控制器去调用其它特定执行层技能完成一次抓取采集，等待判定任务结束，并统计结果。

## 执行步骤

1. 执行采集脚本：
在后台执行采集脚本，根据1-analyze-task的输出来设定参数
```bash
conda activate aloha
python ~/cobot_magic/collect_data/collect_data.py --dataset_dir xxx --task_name xxx --max_timesteps 500 --episode_idx xxx
```
2. 执行动作规划：严格按照collection_plan中设计的步骤去调用对应技能，并传入参数。
3. 结果判定：调用skill `understand-three-view-images` 理解当前场景图像，根据succecss_criteria判断是否完成采集。
4. 结束采集：如果成功，停止采集脚本，进行结果统计；如果未成功，持续等待。
4. 结果统计：根据判定结果更新采集计数，并输出本轮采集的结果统计信息。

## 成功判据与异常兜底

1. **正常闭环**：捕获到目标技能规定的“动作完成并归位”信号，或通过AI图像分析判定任务成功完成。判定成功，采集次数+1。
2. **超时或异常中断**：如果在合理的等待时间或监听日志遇到了错误、卡死等，不增加计次。可以在本轮选择是否简单重试，或直接上抛错误终止本次循环。
3. **自动判定失败**：如果AI图像分析判定任务未成功完成，可选择重试当前任务或直接判定失败。

## 采集结果统计输出格式

在每轮单条任务（不论成败）完毕后，需打印以下字段：

```text
phase: collect
task_name: <你正在执行的任务名>
collect_result: success | failed
collect_count: <当前已成功采集的条数>
total_collect_count: <目标采集的总条数>
need_reset: true | false
need_next_collect: true | false
note: <任意异常细节、原因或成功说明>
```
字段补充说明：
- `need_reset=true`：采集成功而且还需要下一条时（`new_collect_count < target`）。
- `need_next_collect=true`：当尚未达到全量目标、必须继续。

## 与其他环境管理技能协同
本层只关注一次采集和相关执行技能的调用。循环的流转、异常的最终决定由调用的外层机器人控制框架负责。在需要重置环境时，交由 `3-reset-env`技能.

