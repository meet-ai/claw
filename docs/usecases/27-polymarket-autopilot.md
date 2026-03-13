# 27：Polymarket Autopilot（Polymarket 纸面交易）

用 Polymarket API 拉行情，按策略（如 TAIL/BONDING/SPREAD）在本地 DB 记录纸面交易与组合状态，每日发日报到 Discord；纯模拟，不涉及真实资金。

---

## 目标

- 定时拉取 Polymarket 市场数据，按配置策略判断是否「下单」（仅写 paper_trades 与 portfolio 表）。
- 记录 PnL、胜率、持仓；每日早晨发日报（昨日交易、组合、策略表现）到 Discord。
- 可选：根据回测或表现调整策略参数。

---

## 前置条件

- **OpenClaw**：web_fetch/API、postgres/SQLite、Discord、cron；Polymarket API 文档。
- **ZeroClaw**：同上；agent 或脚本能写 DB 与发 Discord。

---

## ZeroClaw 实现

脚本或 agent 定时请求 Polymarket API，按策略逻辑写入 paper_trades 与 portfolio；每日某时汇总过去 24h 交易与当前组合，生成文本发 Discord。SOUL 约定：仅纸面交易，不调用真实下单 API；策略与阈值可放在配置或 memory 中。

---

## OpenClaw 实现

见 [polymarket-autopilot](awesome-openclaw-usecases/usecases/polymarket-autopilot.md)：表结构、策略说明、cron 与日报 prompt。

---

## 易错点

- **明确纸面**：所有逻辑不得调用真实入金/下单接口。
- **合规**：不同地区对预测市场/自动交易有监管要求，仅自用并了解当地法规。
