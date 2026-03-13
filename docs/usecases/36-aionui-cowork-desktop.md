# 36：AionUi Cowork Desktop（AionUi 桌面协作用户端）

在桌面用 AionUi 以 Cowork 方式使用 OpenClaw（文件、终端、网页同屏）；通过 Telegram/WebUI 远程打开 AionUi 时，可用内置「OpenClaw 部署专家」跑 openclaw doctor、修配置、重启网关，实现远程救援。

---

## 目标

- 本地：AionUi 与 OpenClaw 同机，Cowork 界面中直接使用 OpenClaw，可见文件与操作。
- 远程：通过 Telegram 或 WebUI 打开 AionUi，用内置 OpenClaw 部署专家诊断与修复（doctor、改配置、重启），解决「机器不在身边时 OpenClaw 连不上」的问题。
- 可选：同一 AionUi 内多 agent（OpenClaw、Claude Code、Codex 等）统一 MCP 与入口。

---

## 前置条件

- **AionUi**：从 [Releases](https://github.com/iOfficeAI/AionUi/releases) 安装（macOS/Windows/Linux）；OpenClaw 已安装并可被 AionUi 检测。
- **远程**：AionUi 配置 Telegram/WebUI/Lark 等，以便远程访问。

---

## ZeroClaw 实现

AionUi 主要对接 OpenClaw；若 AionUi 支持「自定义 agent」或 ZeroClaw 兼容 OpenClaw 的接口，可类似方式接入。否则 ZeroClaw 用户仍以 CLI/Discord 为主；远程救援需另备 SSH 或 ZeroClaw 的远程管理能力。

---

## OpenClaw 实现

见 [aionui-cowork-desktop](awesome-openclaw-usecases/usecases/aionui-cowork-desktop.md)：安装、OpenClaw 检测、Cowork 与远程救援流程。

---

## 易错点

- **远程安全**：Telegram/WebUI 需鉴权，避免未授权访问。
- **OpenClaw 与 ZeroClaw**：AionUi 文档以 OpenClaw 为主，ZeroClaw 需确认兼容性后再用。
