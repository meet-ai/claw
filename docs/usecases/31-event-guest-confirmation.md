# 31：Event Guest Confirmation（活动嘉宾确认）

按嘉宾名单用 SuperCall 逐个外呼，以活动协调员身份确认是否到场、收集备注（饮食、+1、到达时间等），全部完成后汇总：谁确认、谁拒绝、谁未接、每人备注。

---

## 目标

- 输入：活动信息（名称、时间、地点）+ 嘉宾名单（姓名、电话）。
- 对每人发起一通外呼，说明身份与活动，询问是否到场并记录备注。
- 汇总报告：确认/拒绝/未接 + 每人备注。

---

## 前置条件

- **OpenClaw**：SuperCall plugin（Twilio + OpenAI Realtime、ngrok 等），见 [SuperCall](https://clawhub.ai/xonder/supercall)。
- **ZeroClaw**：当前无 SuperCall；若需实现需自建外呼与 TTS/STT 或接第三方语音 API。

---

## ZeroClaw 实现

无现成 SuperCall 时，可改用「发短信/邮件确认」：agent 按名单生成带链接或回复关键词的确认请求，通过 Twilio/邮件发送，用户手动汇总回复；或对接支持外呼的第三方服务并约定 payload。逻辑与「名单 + 每人一问 + 汇总」一致。

---

## OpenClaw 实现

安装配置 SuperCall 后，提供活动信息与名单，让 agent 按名单依次外呼并汇总。见 [event-guest-confirmation](awesome-openclaw-usecases/usecases/event-guest-confirmation.md)。

---

## 易错点

- **外呼时段**：避免过早/过晚，遵守当地规范。
- **成本**：每通电话产生 Twilio 与模型费用，大名单需注意预算。
