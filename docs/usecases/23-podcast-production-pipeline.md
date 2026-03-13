# 23：Podcast Production Pipeline（播客制作管线）

从选题/嘉宾到录制后物料一条龙：录制前做嘉宾与话题调研、生成大纲与脚本；录制后根据 transcript 生成带时间戳的 show notes、SEO 描述、社媒推广包（X/LinkedIn/Instagram）。

---

## 目标

- **录制前**：输入话题与嘉宾名 → 产出嘉宾背景、话题调研、节目大纲（含 intro、问题列表、back pocket 问题、收尾）。
- **录制后**：输入 transcript → 产出时间戳 show notes、episode 描述、社媒文案包。
- 物料落盘到统一目录（如 ~/podcast/episodes/N/prep 与 publish），可选发 Slack/Discord。

---

## 前置条件

- **OpenClaw**：web search/research、文件读写、Slack/Discord/Telegram；可选 sessions_spawn 并行做调研与写作。
- **ZeroClaw**：web_search、文件系统；能发 channel；无现成 skill 则用规则 + 单次 agent 调用完成各阶段。

---

## ZeroClaw 实现

### 录制前

用户说「我要录一期关于 [TOPIC]，嘉宾 [NAME]」时，agent 执行：调研嘉宾与话题 → 生成大纲（intro、5–7 问题、2–3 备用问题、收尾）→ 写入 workspace/podcast/episodes/N/prep/。

### 录制后

用户粘贴 transcript 或给文件路径，说「生成 show notes 和社媒包」时，agent：生成带时间戳的 show notes、episode 描述、X/LinkedIn/Instagram 文案 → 写入 workspace/podcast/episodes/N/publish/。

SOUL 中约定上述两阶段触发条件与输出格式；可选「把录制后物料发到 Discord 某 channel」。

---

## OpenClaw 实现

见原 usecase [podcast-production-pipeline](awesome-openclaw-usecases/usecases/podcast-production-pipeline.md)：完整 prompt 与目录结构。

---

## 易错点

- **Transcript 格式**：若带时间轴（VTT/SRT），保留时间轴便于生成时间戳 show notes。
- **社媒字数**：X 280 字、各平台风格不同，在规则中写明限制。
