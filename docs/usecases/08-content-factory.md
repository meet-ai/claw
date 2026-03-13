# 08：Content Factory（内容工厂）

研究 → 写作 → 缩略图/配图 流水线，由不同 agent 或 channel 分工，定时（如每日 8 点）跑一轮，结果按类型发到不同 Discord channel（或等价）。

---

## 目标

- **研究 agent**：抓趋势、竞品、社媒热点，输出选题或机会列表。
- **写作 agent**：基于选题写脚本/帖子/ newsletter 草稿。
- **缩略图/配图 agent**：为内容生成封面或配图。
- 结果分 channel 存放（如 #research、#scripts、#thumbnails），支持定时自动跑。

---

## 前置条件

- **OpenClaw**：Discord 多 channel；sessions_spawn/send 或 channel 级路由；x-research-v2 或类似；图像生成（本地或 API）。
- **ZeroClaw**：Discord；cron；若无可视化多 channel 则用单 channel + 规则「研究/写作/配图」分步执行、结果用标题区分。

---

## ZeroClaw 实现

### 1. 用 cron 串起流水线

例如每天 8 点：先跑「研究」→ 将输出写入文件或发到 Discord → 再跑「写作」读上一步结果 → 再跑「配图」。每一步可用 `zeroclaw agent -m "…"` 或脚本调 agent。

### 2. SOUL/AGENTS 约定

```markdown
## Content Factory 流水线

当用户说「跑内容工厂」或收到定时触发时，按序执行：

1. **研究**：用 web_search 或 x-research 查指定领域近 24h 热点与竞品动态，输出 top 5 选题（标题+一句话+链接），写入 workspace/content-factory/research-YYYY-MM-DD.md 或发到 Discord #research。
2. **写作**：读取上一步产出，选一个选题写完整脚本/帖子/ newsletter 草稿，写入 workspace/content-factory/scripts/ 或发到 Discord #scripts。
3. **配图**：为上一步产出生成一张封面或配图说明（若无可调用图像 API，则输出「配图建议」文案），发到 Discord #thumbnails 或写文件。

若为定时任务，每步输出需落盘或发到约定 channel，供下一步或用户查看。
```

### 3. 依赖

- 研究：web_search 或第三方 research skill。
- 写作：主 agent 或单独 session。
- 配图：若有图像 API 则调用；否则只出文案建议。

---

## OpenClaw 实现

建 Discord 三个 channel：#research、#scripts、#thumbnails；用多 agent 或多 session 分别负责三步，上一步结果通过 channel 或共享文件传给下一步。提示词见原 usecase [content-factory](awesome-openclaw-usecases/usecases/content-factory.md)。

---

## 易错点

- **上一步结果未落地**：若全在对话里，下一步 agent 拿不到；必须写文件或发到约定 channel。
- **图像依赖**：ZeroClaw 若无图像 API，只能做「配图建议」文案，不能直接出图。
