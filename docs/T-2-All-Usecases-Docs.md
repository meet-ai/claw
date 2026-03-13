# T-2 全部使用场景文档（与 Tier1 同构）

为所有 36 个使用场景提供与 Tier1 同构的落地文档：目标、前置条件、ZeroClaw/OpenClaw 实现、可复制配置与易错点。

---

## 文档位置约定

| Tier | 场景编号 | 文档位置 |
|------|----------|----------|
| Tier1 | 1–5 | **docs/tier1/**（已存在：01–05 + quick-start + consolidated） |
| Tier2 | 6–11 | docs/usecases/06-xxx.md … 11-xxx.md |
| Tier3 | 12–18 | docs/usecases/12-xxx.md … 18-xxx.md |
| Tier4 | 19–23 | docs/usecases/19-xxx.md … 23-xxx.md |
| Tier5 | 24–36 | docs/usecases/24-xxx.md … 36-xxx.md |

---

## 单篇文档结构（与 Tier1 一致）

每篇包含：

1. **标题**：场景名（中英）
2. **目标**：用列表写清「做了之后能干什么」
3. **前置条件**：ZeroClaw / OpenClaw 各自需要的环境、skill、API
4. **ZeroClaw 实现**：步骤 + 可复制到 SOUL/AGENTS 的规则块或命令
5. **OpenClaw 实现**：与原 usecase 的差异或直接引用 + 提示词
6. **易错点**：2–4 条

源内容来自 `awesome-openclaw-usecases/usecases/<文件名>.md`，保持与 todolist 中「文件」列一致。

---

## 文件清单（已全部生成）

| Tier | 文件 | 说明 |
|------|------|------|
| Tier1 | docs/tier1/ 01–05 + quick-start + consolidated | 已存在 |
| Tier2 | docs/usecases/06-xxx.md … 11-xxx.md | 6 篇 |
| Tier3 | docs/usecases/12-xxx.md … 18-xxx.md | 7 篇 |
| Tier4 | docs/usecases/19-xxx.md … 23-xxx.md | 5 篇 |
| Tier5 | docs/usecases/24-xxx.md … 36-xxx.md | 13 篇 |

索引见 [docs/usecases/README.md](usecases/README.md)。
