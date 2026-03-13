# 33：Phone-Based Personal Assistant（电话入口个人助手）

用户拨打指定号码即可用语音与 agent 对话：查日历、查 Jira、做搜索等；无需装 app，任意电话即可用。

---

## 目标

- 用户来电 → 接通后由 agent 语音问候并询问需求。
- 支持「今天日程」「我的 Jira 票」「搜一下 XXX」等，agent 用日历/Jira/搜索 skill 查并语音回复。
- 适用于开车、双手占用等场景。

---

## 前置条件

- **OpenClaw**：ClawdTalk（Telnyx）、日历 skill、Jira skill、web search。
- **ZeroClaw**：需有语音入口（ClawdTalk 或自建 SIP/语音网关 + STT/TTS）；能调日历/Jira/搜索。

---

## ZeroClaw 实现

若接入 ClawdTalk 或等价服务，将「来电 → 转写 → 发 agent → 回复转 TTS → 播放」串联；agent 侧规则与多通道助手一致（日历/Jira/搜索路由）。无语音入口时无法实现本场景。

---

## OpenClaw 实现

见 [phone-based-personal-assistant](awesome-openclaw-usecases/usecases/phone-based-personal-assistant.md)：ClawdTalk 配置与示例 prompt。

---

## 易错点

- **延迟**：语音往返需控制在可接受范围，优先用快模型。
- **安全**：来电身份校验与敏感操作二次确认，避免误拨或冒充。
