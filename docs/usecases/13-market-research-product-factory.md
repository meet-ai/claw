# 13：Market Research & Product Factory（市场研究与产品工厂）

用 Reddit/X 等近 30 天讨论挖真实痛点，整理成机会列表，再让 agent 针对某一痛点做 MVP；形成「调研 → 选点 → 建产品」闭环。

---

## 目标

- 对指定领域做「过去 30 天 Reddit/X 痛点与需求」调研，输出：痛点排行、具体抱怨与功能需求、现有方案缺口、可做产品方向。
- 用户选一个痛点后，让 agent 建一个最小可用 MVP（如小 web 应用）并交付。
- 可选：每周定时跑一次调研，把结果发到 Telegram/Discord。

---

## 前置条件

- **OpenClaw**：Last 30 Days skill（如 [last30days-skill](https://github.com/mvanhorn/last30days-skill)）；Telegram/Discord；agent 能写代码与部署。
- **ZeroClaw**：需能调 Reddit/X 数据（脚本或第三方 API）；web_search 或等价；若做 MVP 需允许 agent 写代码或调 Cursor。

---

## ZeroClaw 实现

### 1. 调研环节

若无 Last 30 Days skill，可用 web_search 或脚本抓 Reddit/X 近期讨论，将结果整理成「痛点、需求、缺口」列表；或由 agent 用 web_search 多次查询并归纳。

### 2. SOUL/AGENTS 约定

```markdown
## 市场研究与产品工厂

当用户要求对某领域做「市场调研」或「痛点分析」时：
1. 使用 Last 30 Days 或 web_search 查询该领域在 Reddit/X 上的近期讨论。
2. 归纳为：痛点排行、具体抱怨与功能需求、现有方案缺口、可做产品方向，并输出给用户。

当用户基于调研结果说「做一个 XXX 的 MVP」时：
1. 先确认是针对哪条痛点。
2. 实现最小可用方案（如单页 web、CLI 工具），并说明如何运行/部署。
3. 不做过度设计，以可演示、可分享为准。
```

### 3. 定时调研

用 cron 每周执行一次「某领域调研」并将结果发到 Discord/Telegram（同 Morning Brief 的 Webhook 方式）。

---

## OpenClaw 实现

安装 Last 30 Days skill 后，按原 usecase [market-research-product-factory](awesome-openclaw-usecases/usecases/market-research-product-factory.md) 的 prompt 配置调研与「建 MVP」的流程；可搭配 Telegram 接收周报。

---

## 易错点

- **数据来源合规**：Reddit/X 抓取需遵守各站 ToS 与限速；使用官方 API 或合规 skill 更稳。
- **MVP 范围**：明确「最小可用」，避免 agent 做成一整套产品。
