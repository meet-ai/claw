# 18：Family Calendar & Household Assistant（家庭日历与家务助手）

聚合多日历为每日简报；监控短信/iMessage 识别预约并自动建日历事件（含通勤缓冲）；管理 pantry/冰箱库存与采购清单；支持拍照录入（如学校日历、冰箱内容）。

---

## 目标

- 早晨发送聚合后的「今日事件」简报（工作、家庭、学校等多日历），并标冲突与天气。
- 从短信/iMessage 中识别「预约/会议」类内容，自动创建日历事件并加前后缓冲时间。
- 维护家庭库存（pantry/冰箱），支持文本或拍照更新；按需生成采购清单。

---

## 前置条件

- **日历**：Google Calendar / Apple Calendar 等 API 或 ical 源。
- **消息**：iMessage 需 macOS 且需相应 skill 或脚本；短信需可读接口。
- **OpenClaw**：日历 API、imessage skill、Telegram/Slack 家庭频道、文件或 DB 存库存。
- **ZeroClaw**：若无可读 iMessage，则只能做「日历聚合 + 手动或其它方式录入预约」；库存可用文件或 SQLite。

---

## ZeroClaw 实现

### 1. 日历聚合

用脚本或 agent 拉取多个 ical/API 源，合并为「今日 + 未来 3 天」列表，去重与冲突检测；每天 8 点生成简报发 Discord/Telegram。若 agent 无直接日历 API，可由 cron 脚本拉取后写文件，agent 读文件生成简报。

### 2. 预约识别（若无可读消息源）

无法读 iMessage 时，可约定「用户把预约原文粘贴给 agent」→ agent 解析时间、地点、参与人并生成日历事件描述或 ical，用户自行导入；或由 agent 调日历 API 创建（若已配）。

### 3. 库存与采购

在 SOUL 中约定：用户说「买了 2 瓶牛奶」「没鸡蛋了」或发冰箱照片（若支持 vision）时，更新 workspace 下 `household/inventory.json`（或 SQLite）；用户问「还有什么」「采购清单」时，基于库存与阈值生成列表。

```markdown
## 家庭库存

维护 household/inventory.json：item、quantity、location、last_updated。
用户说「买了 X」「Y 用完了」→ 更新对应项。
用户问「缺什么」「采购清单」→ 列出低于阈值的项并可选按食谱补全。
```

---

## OpenClaw 实现

见原 usecase [family-calendar-household-assistant](awesome-openclaw-usecases/usecases/family-calendar-household-assistant.md)：多日历源、iMessage 监控、通勤缓冲、库存与拍照录入的完整配置。

---

## 易错点

- **日历权限**：工作日历可能禁止外传，只能聚合「可访问」的日历。
- **消息监控**：iMessage 仅在 macOS 且需相应权限；ZeroClaw 若无则只能做「粘贴原文 → 解析」的半自动。
