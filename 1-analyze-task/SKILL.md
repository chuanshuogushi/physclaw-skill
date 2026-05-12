---
name: 1-analyze-task
description: 先分析任务并生成采集/复位计划，然后循环执行采集+复位直至完成。当用户提到"分析任务"、"步骤拆解"、"学习某个任务"时触发。
---

# 1-analyze-task

该技能将自然语言请求转化为两步明确的工作流：**阶段 A（任务分析与计划生成）**和**阶段 B（自动化采集与环境复位循环）**。必须严格按序执行。

## Workflow

### 阶段 A：任务分析与计划生成 (Task Analysis)
1. **环境感知**：调用 `understand-three-view-images` 技能提取当前场景与物体信息。
2. **确认目标**：结合任务描述与可用技能（如 `pick-and-place`），明确达成任务的动作目标及技能调用参数。
3. **计划设计**：
   - **采集计划**：设计单轮采集的完整动作链及 Shell 命令 (`collection_command`)。
   - **采集成功标准**：设定采集成功的明确判定条件及 Prompt。
   - **复位计划**：设计将环境恢复至采集前状态的动作链及 Shell 命令 (`reset_command`)。
   - **复位成功标准**：设定复位成功的明确判定条件及 Prompt。
4. **保存与确认（卡点）**：将分析结果严格按照【分析结果格式】写入`分析结果路径`。完成后**必须**向用户通报计划，并询问是否确认继续。**未收到用户的明确同意，绝不能进入阶段 B。**

### 阶段 B：自动化采集与复位循环 (Collect & Reset Loop)
>  *前提：阶段 A 已完成，且用户已明确确认同意。*

1. **读取计划**：读取 `analyze_result.yaml`，获取各项指令、prompt_for_judging_collect、prompt_for_judging_reset、及需要采集的总条数 (`need_collect_count`)。
2. **循环执行**：检查 `current_collect_count < need_collect_count`，若满足则进入本轮循环：
   - **[1] 采集动作**：按 `collection_command` 执行 Shell 命令。执行完毕后 `sleep 10` 等待环境稳定。
   - **[2] 判定采集**：调用 `~/.openclaw/workspace/skills/understand-three-view-images/scripts/auto_understand_images.sh --prompt <prompt_for_judging_collect>`：
     - 若成功，进入复位环节。
     - 若失败，从采集判定重试；若 `collect_attempts > 3`，暂停并呼叫人工介入。
   - **[3] 复位动作**：按 `reset_command` 执行 Shell 命令。执行完毕后 `sleep 10` 等待环境稳定。
   - **[4] 判定复位**：调用 `~/.openclaw/workspace/skills/understand-three-view-images/scripts/auto_understand_images.sh --prompt <prompt_for_judging_reset>`：
     - 若成功，复位通过。
     - 若失败，重新执行复位动作；若 `reset_attempts > 3`，暂停并呼叫人工介入。
   - **[5] 记录与汇报**：将本轮结果按【采集日志格式】追加至`采集日志路径`，向用户通报本轮状态与当前进度，自动进入下一轮循环。

## Example
**用户的任务**："清理桌面（目标采集 10 条）"

**阶段 A**：
1. 系统发现桌上有苹果、储物盒等。
2. 系统规划：采集目标为“调用 pick-and-place 把苹果放进储物盒”；复位目标为“调用 pick-and-place 从储物盒拿出苹果随机放桌面”。
3. 设定判定条件：采集成功要求苹果在储物盒中；复位成功要求苹果回桌面。
4. 将规划存入 `analyze_result.yaml`，向用户发送："分析已完成，将执行 pick-and-place 采集十轮。是否确认开始？"

**阶段 B**（用户回复“确认”后启动）：
1. 读取规划，开始第 1 轮采集。
2. 执行“放苹果”动作 -> 等待 -> 视觉判定（成功）。
3. 执行“拿苹果”复位 -> 等待 -> 视觉判定（成功）。
4. 在 `collect_log.yaml` 追加 Episode 1 的成功日志，并通知用户：“第 1/10 轮采集完成并复位，准备开始第 2 轮”。
5. 自动循环执行直至 10 轮完成或发生异常。

## Output Format

### [1] 分析结果存储
- **路径**：`/home/user/.openclaw/workspace/skills/self-learning/analyze_result.yaml`
- **分析结果格式**：
```text
task_name: <正在分析的任务名>
dataset_dir: <数据存储总目录>
need_collect_count: <需要采集的总条数>
task_description: <对任务的理解和补充说明>
collection_plan: <采集方案的自然语言描述，包含技能调用序列和参数设计>
- step_1: <第一步调用哪个技能，传入什么参数，预期结果是什么>
collection_command: <采集方案的 shell 命令格式>
- step_1: <第一步的 shell 命令，包含技能调用和参数>
reset_plan: <复位方案的自然语言描述>
- step_1: <第一步调用哪个技能，传入什么参数，预期结果是什么>
reset_command: <复位方案的 shell 命令格式>
- step_1: <第一步的 shell 命令，包含技能调用和参数>
collect_success_criteria: <采集成功的判定标准，如何确认任务完成>
prompt_for_judging_collect: <询问是否完成采集的提示词>
reset_success_criteria: <复位成功的判定标准，如何确认环境已恢复>
prompt_for_judging_reset: <询问是否完成复位的提示词>
```

### [2] 采集日志存储
- **路径**：`/home/user/.openclaw/workspace/skills/self-learning/collect_log.yaml`
- **采集日志格式**（以数组条目追加）：
```text
- episode_idx: <数据序号>
  phase: collect
  current_collect_count: <目前成功采集的条数>
  collect_result: success | failed
  collect_attempts: <本次采集尝试次数>
  reset_result: success | failed
  reset_attempts: <本次复位尝试次数>
```