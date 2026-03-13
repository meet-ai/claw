# Tier1 使用场景实现指南

---

## Tier 是什么？整体思路是什么？

**Tier = 档次 / 批次**（不是技术专有名词）。  
在 [OpenClaw 场景 Todolist](../openclaw-usecases-todolist.md) 里，我们把 30+ 个使用场景按**价值高低**分档：

- **Tier 1**：最高价值、最先做的 5 个（记忆、知识库、每日简报、会议纪要、统一入口）
- **Tier 2**：高价值，第二批（自治项目管理、多 Agent 团队、内容工厂等）
- **Tier 3、4、5**：再往后按价值排

**整体思路**可以理解成三步：

1. **选一批**：从所有场景里挑出「最值得先做」的一批，叫 Tier1。
2. **定依赖**：这 5 个之间有顺序——先有「记忆」和「知识库」，简报和会议纪要才能用上它们；最后用「统一入口」把前面能力串起来。
3. **落到你机器上**：在你这边的 ZeroClaw workspace 里，通过 SOUL/AGENTS 的规则 + cron 等，把这 5 个能力实现出来。本目录的文档就是「怎么在 ZeroClaw 上实现 Tier1 这 5 个」。

所以：**Tier1 = 第一档要做的 5 个场景**；**TIER1.md** 只是「这 5 个场景对应的行为规则」放在一个文件里时的文件名，方便和 SOUL.md、AGENTS.md 区分。

---

## 文档索引

设计说明见 [Tier1 设计](../design/tier1-openclaw-usecases.md)，任务追踪见 [T-1 Tier1 实现](../T-1-Tier1-Implementation.md)。

**→ 复制后如何用：见 [快速上手（具体如何使用）](quick-start.md)。**  
**→ 避免 SOUL 越写越长：Tier1 规则用 [合并版单块](tier1-rules-consolidated.md)，只维护一块。**

| 顺序 | 场景 | 文档 |
|------|------|------|
| 1 | Second Brain | [01-second-brain.md](01-second-brain.md) |
| 2 | Knowledge Base (RAG) | [02-knowledge-base.md](02-knowledge-base.md) |
| 3 | Custom Morning Brief | [03-morning-brief.md](03-morning-brief.md) |
| 4 | Meeting Notes & Action Items | [04-meeting-notes.md](04-meeting-notes.md) |
| 5 | Multi-Channel Personal Assistant | [05-multi-channel-assistant.md](05-multi-channel-assistant.md) |

建议按 1→2→3→4→5 顺序配置；2 若使用 OpenClaw + knowledge-base skill 可与 1 并行。
