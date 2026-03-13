# 35：X Account Analysis（X 账号质量分析）

对用户自己的 X 账号做「内容质量」分析（而非仅看数字）：什么模式容易爆、什么话题互动高、为何有时高赞有时低赞等；需 Bird skill 与 X 登录态（cookie/auth_token、ct0）。

---

## 目标

- 拉取用户最近 N 条推文，结合互动数据做定性分析。
- 回答：爆款规律、高互动话题、表现波动原因等，用于改进发帖策略。
- 建议用单独 ClawdBot 账号做分析，避免主账号 cookie 混用。

---

## 前置条件

- **OpenClaw**：Bird skill、X 登录 cookie（auth_token、ct0）配置。
- **ZeroClaw**：需能调 X API 或 Bird 等价能力读用户时间线；cookie 通过环境或配置注入，不写进 SOUL。

---

## ZeroClaw 实现

若本机有 Bird 或可读 X 的脚本，agent 在用户说「分析我的 X 账号」时执行该脚本（传入 cookie 路径或 env），解析输出后做归纳与建议。SOUL 约定：仅分析用户本人账号、不发文不点赞；cookie 从安全存储读。

---

## OpenClaw 实现

见 [x-account-analysis](awesome-openclaw-usecases/usecases/x-account-analysis.md)：Bird 安装、X cookie 获取、分析 prompt。

---

## 易错点

- **Cookie 安全**：不要提交到仓库或写在对话里；用环境变量或本地配置文件。
- **合规**：仅分析自己账号，遵守 X 平台规则。
