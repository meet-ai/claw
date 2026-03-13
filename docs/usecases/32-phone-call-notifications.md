# 32：Phone Call Notifications（电话通知）

当某条件满足（如价格异动、紧急邮件、日程提醒）时，agent 主动外呼用户，用语音告知并支持对话追问；用 clawr.ing 等托管通话能力，无需自建 Twilio。

---

## 目标

- 监控类任务（价格、邮件、日程）在满足「需立即提醒」时，不只用消息，而是发起一通电话。
- 用户接听后听摘要并可追问（如「哪个邮件？」「当前价格？」），agent 实时回应。
- 通话由 clawr.ing 等处理，agent 不直接持 SIP/Trunk 配置。

---

## 前置条件

- **OpenClaw**：clawr.ing（或等价）skill、heartbeat/cron 做监控判断。
- **ZeroClaw**：需能触发外呼（脚本调 clawr.ing API 或等价）；cron/heartbeat 中判断「是否达到电话阈值」。

---

## ZeroClaw 实现

在监控逻辑（cron 或 heartbeat）中：若判定需电话提醒（如价格跌超 5%），调用 clawr.ing API 发起外呼，payload 含简短说明与上下文；用户接听后的对话由服务侧与模型完成。SOUL 约定「什么条件触发电话」与「电话内容摘要」，避免滥用（仅重要时呼叫）。

---

## OpenClaw 实现

见 [phone-call-notifications](awesome-openclaw-usecases/usecases/phone-call-notifications.md)：clawr.ing 配置、晨间简报外呼与价格告警示例。

---

## 易错点

- **阈值清晰**：避免频繁呼叫导致用户忽略；仅真正重要时用电话。
- **隐私**：通话内容不落库或仅按服务方政策处理。
