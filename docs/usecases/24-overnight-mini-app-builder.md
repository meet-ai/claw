# 24：Overnight Mini-App Builder（过夜迷你应用构建）

用户把目标/使命一次性灌给 agent，agent 每日自动生成 4–5 条「可自主完成」的任务并执行，可选每晚自动建一个小 MVP（如新 SaaS 点子、小工具），结果跟踪在 Kanban 或任务文件上。

---

## 目标

- 用户提供目标列表（职业/个人/业务），agent 记住并据此每天生成可执行任务。
- Agent 自主安排并执行这些任务（研究、写脚本、做功能、写内容等），并更新任务状态。
- 可选：每晚自动建一个「惊喜迷你应用」MVP，次日可见；Kanban 或 AUTONOMOUS.md + tasks-log.md 跟踪进度。

---

## 前置条件

- **OpenClaw**：Telegram/Discord、sessions_spawn/send、Next.js 或等价（Kanban）；AUTONOMOUS.md 与 tasks-log 约定（子 agent 只追加 log 不编辑 AUTONOMOUS）。
- **ZeroClaw**：cron、能执行多步任务与写文件；若无可视化 Kanban 则用文件列表示意。

---

## ZeroClaw 实现

在 SOUL 中约定：每日某时（如 8 点）根据 memory 中的用户目标生成 4–5 条可执行任务，写入 AUTONOMOUS.md 或任务列表；执行过程更新状态；子任务完成时只向 tasks-log 追加、不改 AUTONOMOUS。若做「每晚小 MVP」，cron 在夜间触发一次「从目标中选一个方向建最小可用产品」的 agent 调用。

---

## OpenClaw 实现

见 [overnight-mini-app-builder](awesome-openclaw-usecases/usecases/overnight-mini-app-builder.md)：目标 brain dump、每日任务生成与执行、Kanban、AUTONOMOUS.md 与 tasks-log 的竞态避免规则。

---

## 易错点

- **子 agent 写同一文件**：必须约定「子 agent 只追加 tasks-log，不编辑 AUTONOMOUS」，避免竞态。
- **AUTONOMOUS 体积**：只保留目标与待办，已完成归档到别处，避免每次加载 token 过多。
