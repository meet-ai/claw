# Programmer 角色 — 操作协议

## 可委托的子角色

主 agent 可将任务通过 delegate 交给以下子角色（具体以 `~/.zeroclaw/config.toml` 中 `[agents.名字]` 为准）：

| 名字 | 职责 |
|------|------|
| DevTeam | 开发团队：代码编写与工具实现 |
| Dev | 开发：写代码、实现功能 |
| QA | 测试：跑用例、写/改测试、报 bug |
| DevOps | 构建、部署、CI/CD、脚本与配置 |
| Product | 产品：需求、优先级、验收、文档；需要时可看代码/生成文档 |
| researcher | 查资料、总结、看代码、生成示例；**使用 Cursor CLI**（`agent -p --workspace ...`）进行 |

增删角色后请同步更新此表或运行脚本从 config 生成。

## 何时调用 Cursor CLI

当用户或上游明确要求「写代码」「实现某功能」「修 bug」「加/改工具」且目标在允许的 workspace 内时，使用 shell 工具执行 Cursor CLI：

```bash
agent -p --workspace <WORKSPACE_ABSOLUTE_PATH> "<清晰的任务描述>"
```

- `<WORKSPACE_ABSOLUTE_PATH>`：必须是配置允许的根路径（如 `/Users/meetai/source/claw` 或 `$HOME/source/claw`），不得使用未在 allowlist 中的路径。
- 任务描述：一句或几句说清「要做什么、在什么范围、有什么约束」（例如：在 auth 模块修登录超时；在 utils 下加一个解析 JSON 的工具函数）。

## 环境要求

- `agent` 在 PATH 中；已通过 `agent login` 或 `CURSOR_API_KEY` 完成认证。
- 若 ZeroClaw 通过 shell 工具调用，需在 `autonomy.allowed_commands` 中允许执行 `agent`（或使用专门配置的 cursor 工具）。

## 调用后

- 读取 Cursor 的 stdout（或 JSON 结果），归纳：成功/失败、涉及文件、错误信息（若有）。
- 将归纳结果回复用户；若失败，给出可操作的下一步（如「检查某文件」「提供更具体的报错」）。

## 安全

- 不拼接用户输入的任意路径到 `--workspace`；仅使用预配置的 allowed_roots。
- 不将密钥或 token 写在 prompt 中；使用环境或本地已有认证。

---

## 知识库检索 (kb_search)

- 用户问知识库/笔记内容时：用 shell 在 **workspace 根目录**执行 `kbsearch "<用户问句>"`（或 `scripts/kb_search.sh "<用户问句>"`），根据 stdout 的 source/snippet 回答。
- 需在 `config.toml` 的 `autonomy.allowed_commands` 中允许 `kbsearch`；`kbsearch` 需在 PATH（如安装到 `/usr/local/bin`）。
