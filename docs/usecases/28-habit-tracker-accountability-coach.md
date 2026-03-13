# 28：Habit Tracker & Accountability Coach（习惯追踪与问责教练）

按用户设定的习惯与时间点，定时发消息询问「今天做了吗」，根据回复更新 streak 与记录；语气根据表现调整（连续则鼓励，连续缺则温和督促）；可选周报（完成率、 streak、规律分析）。

---

## 目标

- 用户定义若干习惯及检查时间（如 7:30 晨练、20:00 阅读），agent 到点发 Telegram/短信询问。
- 根据回复更新本地记录（如 habits/log.json），维护 streak，回复带 streak 的鼓励或温和提醒。
- 可选每周日发周报：各习惯完成率、当前 streak、规律建议。

---

## 前置条件

- **OpenClaw**：Telegram 或 Twilio（短信）、cron、文件或 DB 存记录。
- **ZeroClaw**：cron、能发 Discord/Telegram（或通过 Webhook 转短信）；写文件存习惯状态。

---

## ZeroClaw 实现

Cron 按习惯配置在对应时间触发 agent 或脚本：向用户发「今天 [习惯] 完成了吗？」；根据用户回复解析 yes/no，更新 log.json 与 streak，并回复一句带 streak 的反馈。周报可由周日某时 cron 汇总 log 后生成并发送。SOUL 约定习惯列表与检查时间（可从 memory 或配置文件读）。

---

## OpenClaw 实现

见 [habit-tracker-accountability-coach](awesome-openclaw-usecases/usecases/habit-tracker-accountability-coach.md)。

---

## 易错点

- **习惯数量**：3–5 个为宜，过多易疲劳忽略。
- **勿过度催促**：缺勤时提醒一次即可，避免刷屏。
