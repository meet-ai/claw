# Cursor 与 ZeroClaw Skills 对比与合并

## 格式对比

| 维度 | Cursor | ZeroClaw（Open Skills 来源） |
|------|--------|------------------------------|
| **目录** | `.cursor/skills/<skill-name>/` | `~/.zeroclaw/workspace/skills/<skill-name>/`（或同结构） |
| **主文件** | `SKILL.md` 必需 | `SKILL.md` 必需 |
| **frontmatter** | `name`（≤64 字、小写连字符）、`description`（≤1024 字） | `name`（kebab-case）、`description`（一句 + “Use when: ...”） |
| **正文** | 任意 Markdown，无强制结构 | 推荐：When to use、Required tools、Skills（含可执行示例）、Output format、Agent prompt、Troubleshooting、See also |
| **额外文件** | 可选：reference.md、examples.md、scripts/ | 无约定；部分 skill 有 description_*.txt（多语言） |

结论：**单文件 SKILL.md + YAML 里 name/description + Markdown 正文** 两边都认，可共用同一份文件。

---

## 兼容性

| 场景 | 是否兼容 | 说明 |
|------|----------|------|
| 仅含 name + description + 正文的 SKILL.md | ✅ | 两边都能加载、按内容用 |
| Cursor 侧多文件（如 ddd-reference/*.md） | ✅ | ZeroClaw 只读 SKILL.md，子文档作为链接目标仍有效 |
| Open Skills 风格（When to use、Agent prompt、代码块） | ✅ | Cursor 当普通 Markdown 读，触发仍靠 description |
| description_*.txt（如 neversight-skills_feed-zeroclaw） | ⚠️ | Cursor 不用；若 ZeroClaw 支持 i18n 则仅 ZeroClaw 用 |
| name 与目录名不一致 | ⚠️ | Cursor 以目录名为 skill 名；Open Skills 模板要求 name 与目录名一致，建议统一 |

---

## 合并策略

### 1. 共用一个目录（推荐）

用符号链接让两边指向同一目录，见 [Skills 与 ZeroClaw/Cursor 共用](skills-shared-zeroclaw-cursor.md)。  
无需改格式，一份 SKILL.md 同时给 Cursor 和 ZeroClaw 用。

### 2. 新建/改编 skill 时的约定

若希望同一 skill 在两边都好用，建议：

- **frontmatter**：保留 `name`、`description`；name 与目录名一致（kebab-case）。
- **description**：包含「做什么」和「何时用」（触发词/场景），便于 Cursor 匹配；若给 ZeroClaw 用可加一句 “Use when: ...” 风格。
- **正文**：
  - Cursor：可任意分节（概念、索引、检查清单等）。
  - 若考虑 ZeroClaw/Open Skills：可加「When to use」「Required tools」「可执行示例」「Agent prompt」等节，两边都能读。

### 3. 从 Open Skills 安装到本仓库

```bash
# 克隆或安装到本地后，复制到 .cursor/skills/
cp -r ~/open-skills/skills/pdf-manipulation .cursor/skills/
# 或 symlink（见 skills-shared-zeroclaw-cursor.md）后 zeroclaw skills list 即可见
```

### 4. 从本仓库 Cursor skills 给 ZeroClaw 用

保持现有 `.cursor/skills/<name>/SKILL.md` 结构，用：

```bash
ln -s /path/to/claw/.cursor/skills ~/.zeroclaw/workspace/skills
```

ZeroClaw 会列出所有子目录为 skill；每个目录内只要有 SKILL.md 即可，其他 .md 仅作为链接内容。

---

## 差异小结

| 项目 | Cursor | ZeroClaw |
|------|--------|----------|
| 触发方式 | 靠 description 匹配用户问题 | 同左 + Open Skills 推荐在正文写 “When to use” / “Agent prompt” |
| 多文件 | 支持同目录下多 .md / scripts | 主要用 SKILL.md，其它文件不参与索引 |
| 多语言 | 无约定 | 部分 feed 带 description_*.txt |
| 正文结构 | 不强制 | Open Skills 模板建议固定段落，便于 agent 执行 |

合并时：**目录 + SKILL.md 统一维护，用 symlink 共享；frontmatter 保持 name/description；正文可兼顾 Cursor 的灵活与 Open Skills 的“When to use + 可执行示例”风格，即可两边通用。**
