---
name: self-learning
description: 机械臂自主学习技能，依次调用分析、采集、复位等技能。
---

# 机械臂自主学习技能

本技能负责调度其他技能完成自主学习。

## Workflow
1. **步骤1：任务分析** - 阅读 `1-analyze-task`，给出采集和复位方案。
新建采集日志，记录task_name，dataset_dir, need_collect_count.
`/home/user/.openclaw/workspace/skills/self-learning/collect_log.yaml`
2. **步骤2：数据采集** - 阅读 `2-self-collect-data`，采集一条数据。


3. **步骤3：环境复位** - 阅读 `3-reset-env`，复位环境。
4. **步骤4：循环迭代** - 循环调用采集方案和复位方案，达到目标次数后结束。

## 交互规范
每步完成后，使用以下简明格式向用户汇报：
```text
✅ 步骤 [X]: [操作名] 执行完毕 / [输出结果简述]
```

*注：遇到技能调用失败时，直接向用户展示报错原因，并提供重试或中止的选项，切勿擅自长篇大论或重复执行。禁止修改系统ros和conda环境*
