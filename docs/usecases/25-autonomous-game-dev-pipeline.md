# 25：Autonomous Game Dev Pipeline（自治游戏开发管线）

用队列（development-queue.md）驱动游戏开发，严格「Bugs First」：先修 bug 再做新功能；单次只修一个 bug；实现、注册、文档、Git 流程（分支、提交、合并）由 agent 按规则自动执行。

---

## 目标

- 从 development-queue 取下一款待开发游戏（或 bugs/ 下第一个 bug），按 game-design-rules 与 backlog 实现。
- 完成后更新 games-list.json、CHANGELOG、master-game-plan、development-queue，并走 Git 流程（feature 分支、conventional commit、合并）。
- Bugs 优先：bugs/ 非空时只处理按字母序第一个 bug，不碰队列。

---

## 前置条件

- **OpenClaw**：Git、文件系统、可执行脚本；game-design-rules.md、games-backlog、bugs/、development-queue.md 等约定结构。
- **ZeroClaw**：同上；需允许 shell 执行 git 与可能的本机构建。

---

## ZeroClaw 实现

在 AGENTS 中约定：每次被触发（cron 或用户）时，先 list_dir bugs/；若有文件则取第一个，创建 fix/ 分支修该 bug、更新状态、合并；若无则读 development-queue 取 [NEXT]，按规则实现、注册、文档、Git 提交流程。规则与 prompt 结构参考原 usecase，需严格约束「单次只做一件」「Bugs First」。

---

## OpenClaw 实现

见 [autonomous-game-dev-pipeline](awesome-openclaw-usecases/usecases/autonomous-game-dev-pipeline.md)（含完整系统指令与 Bugs First 逻辑）。

---

## 易错点

- **Bugs First**：必须优先于队列，且一次只修一个，避免范围蔓延。
- **Git**：禁止直接推 main；用 feature/fix 分支 + 合并，避免冲突与历史混乱。
