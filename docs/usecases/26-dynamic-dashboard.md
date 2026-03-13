# 26：Dynamic Dashboard（动态仪表盘）

多数据源（GitHub、Twitter、Polymarket、本机资源等）由 subagent 并行拉取，写入 metrics 表，聚合成统一仪表盘文本或 HTML 发到 Discord；支持按条件告警（如 star 骤变、CPU 过高）。

---

## 目标

- 定时（如每 15 分钟）并行拉取各源数据，写入 DB，生成一段结构化仪表盘（文本或 HTML）。
- 发到 Discord #dashboard；可选存历史做趋势。
- 检查告警条件（如 GitHub star 变化、CPU >90%），触发时 ping 用户。

---

## 前置条件

- **OpenClaw**：sessions_spawn、github(bird)、web_fetch、postgres/SQLite、Discord、cron。
- **ZeroClaw**：能并行调多个数据源（脚本或 agent 多轮）、写 DB、发 Discord；cron。

---

## ZeroClaw 实现

Cron 周期性执行：脚本或 agent 拉取 GitHub（gh CLI）/Twitter/系统指标等，写入 metrics 表；再生成汇总文本（或 HTML 文件），通过 Webhook 发 Discord。告警逻辑可在同一脚本中判断阈值并单独发一条消息。SOUL 可约定「用户说『仪表盘』时」即时跑一次并回复。

---

## OpenClaw 实现

见 [dynamic-dashboard](awesome-openclaw-usecases/usecases/dynamic-dashboard.md)：subagent 并行、metrics/alerts 表、Discord 投递与告警示例。

---

## 易错点

- **API 限速**：GitHub/Twitter 等需控制频率与 token。
- **敏感信息**：仪表盘内容不要包含密钥或内部链接，避免发到公开 channel 泄露。
