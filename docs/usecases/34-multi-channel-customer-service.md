# 34：Multi-Channel Customer Service（多通道客服）

WhatsApp、Instagram DM、邮件、Google 评论等统一到一个「收件箱」，由 agent 按知识库与路由规则自动回复（FAQ、预约、投诉升级）；支持测试模式与人工升级。

---

## 目标

- 多渠道消息进入统一逻辑：识别渠道与意图（FAQ/预约/投诉/评论）。
- FAQ 与预约类用知识库与规则自动回复；投诉与敏感类标记并转人工。
- 可选测试模式：回复带 [TEST] 且不发真实渠道，便于验收。

---

## 前置条件

- **OpenClaw**：WhatsApp Business API、Instagram Graph、gog（Gmail）、Google Business Profile、AGENTS 路由与知识库。
- **ZeroClaw**：需能收多渠道消息（通过 n8n 或各渠道 webhook 汇聚），agent 按 body 与渠道路由并回写；或单 channel 模拟多渠道来源。

---

## ZeroClaw 实现

若消息通过 webhook 汇聚到单一入口，agent 读 payload 中的 channel 与内容，按 AGENTS 规则做意图分类与回复生成，再通过 n8n 或各渠道 API 回发。知识库（FAQ、营业时间、价格）放在 SOUL 或外部 KB。测试模式下降级为「只写日志/发到测试 channel」。

---

## OpenClaw 实现

见 [multi-channel-customer-service](awesome-openclaw-usecases/usecases/multi-channel-customer-service.md)：渠道连接、知识库、路由与测试模式。

---

## 易错点

- **升级规则**：投诉、退款等必须转人工，避免 agent 越权承诺。
- **语言**：根据客户语言自动选回复语言，在规则中写明。
