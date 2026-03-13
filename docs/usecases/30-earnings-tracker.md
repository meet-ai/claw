# 30：Earnings Tracker（财报追踪）

每周日扫描下周科技/AI 公司财报日历，筛选用户关注标的并投递列表；按财报日 one-shot 在财报发布后拉取结果并生成摘要（beat/miss、要点、AI 相关），发到 Telegram「earnings」topic。

---

## 目标

- 每周日定时搜索下周财报日历，过滤用户关注公司（如 NVDA、MSFT、META 等），发列表到 channel。
- 用户确认要跟踪的标的后，按财报日设置 one-shot 任务；财报发布后搜索结果、生成摘要并发送。
- 记忆用户常跟标的，下次自动建议。

---

## 前置条件

- **OpenClaw**：web_search、cron、Telegram topic；one-shot 或按时间触发的任务能力。
- **ZeroClaw**：web_search 或脚本、cron、zeroclaw cron add-at 或等价「单次定时」、发 Discord/Telegram。

---

## ZeroClaw 实现

周日 cron 用 web_search 拉财报日历，过滤后发 Discord；用户回复要跟的标的时，agent 为每个标的的财报日添加 zeroclaw cron add-at 单次任务，到点后执行「搜索该公司财报结果 → 生成摘要 → 发 channel」。关注列表存 memory 或文件。

---

## OpenClaw 实现

见 [earnings-tracker](awesome-openclaw-usecases/usecases/earnings-tracker.md)。

---

## 易错点

- **时间与时区**：财报发布时间多为美东，需统一时区与 cron 表达。
- **摘要来源**：明确基于公开报道，不构成投资建议。
