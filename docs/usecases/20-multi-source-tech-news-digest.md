# 20：Multi-Source Tech News Digest（多源科技资讯摘要）

从 RSS、Twitter/X、GitHub releases、Web 搜索等多层数据源聚合科技资讯，去重、打分后生成每日摘要，发到 Discord/邮件/Telegram。

---

## 目标

- 定时（如每日 9 点）拉取多源：RSS（数十个源）、X KOL、GitHub releases、Brave 搜索等。
- 合并去重（按标题相似度）、质量打分（来源权重、多源、时效、互动），产出摘要。
- 投递到 Discord #tech-news 或邮件/Telegram；支持自然语言「加一个 RSS」「加一个 Twitter」「生成过去 24h 摘要」。

---

## 前置条件

- **OpenClaw**：tech-news-digest skill（ClawHub）；可选 gog 发邮件；X_BEARER_TOKEN、BRAVE_API_KEY、GITHUB_TOKEN 可选。
- **ZeroClaw**：需能跑多源拉取与打分（自写脚本或复用 [draco-agent/tech-news-digest](https://github.com/draco-agent/tech-news-digest)）；cron；发 Discord/邮件。

---

## ZeroClaw 实现

若社区有 tech-news-digest 的独立脚本或容器，可 cron 调用其输出，再由 agent 做简短归纳后发 Discord；或直接由脚本发 Webhook。SOUL 中可约定「用户说加源时」更新配置（若脚本支持配置文件）。

---

## OpenClaw 实现

```text
安装 tech-news-digest。每天 9 点生成科技资讯摘要，发到 Discord #tech-news 和我的邮箱。把我的自定义源记在 memory 里。
```

详见 [multi-source-tech-news-digest](awesome-openclaw-usecases/usecases/multi-source-tech-news-digest.md)。

---

## 易错点

- **Token**：X/GitHub/Brave 的 token 不要写进 SOUL；用环境变量或技能配置。
- **源过多**：首次可先用默认源，再按需加自定义 RSS/X/GitHub。
