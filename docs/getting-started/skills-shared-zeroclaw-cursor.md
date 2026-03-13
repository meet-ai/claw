# Skills 同时给 ZeroClaw 和 Cursor 使用

## 路径约定

| 端 | 路径 |
|----|------|
| **Cursor** 项目级 | 项目内 `.cursor/skills/<skill-name>/`（含 SKILL.md） |
| **Cursor** 用户级 | `~/.cursor/skills/<skill-name>/` |
| **ZeroClaw** | `~/.zeroclaw/workspace/skills/`（`zeroclaw skills install` 安装到此） |

两边都是「一个 skill = 一个目录 + SKILL.md」，格式兼容。

---

## 做法一：以当前仓库为唯一来源（推荐）

技能只维护在 **本仓库** `.cursor/skills/`，ZeroClaw 通过符号链接读同一份目录。

```bash
# 确保 ZeroClaw workspace 存在
mkdir -p ~/.zeroclaw/workspace

# 删掉默认 skills 目录（若存在），改为指向本仓库
rm -rf ~/.zeroclaw/workspace/skills
ln -s /Users/meetai/claw/.cursor/skills ~/.zeroclaw/workspace/skills
```

效果：

- 在 Cursor 里打开本仓库 → 使用 `.cursor/skills/`，即共用技能。
- 运行 `zeroclaw skills list` → 列出同一批技能。
- 增删改 skill 只需在 `.cursor/skills/` 里做一次。

注意：若仓库路径不是 `/Users/meetai/claw`，把上面 `ln -s` 的源路径改成你本机的 `claw` 仓库绝对路径。

---

## 做法二：以用户目录为唯一来源（全局共用）

希望所有 Cursor 项目、ZeroClaw 都共用同一套技能时，以用户目录为唯一来源。

```bash
# 建一个共用目录
mkdir -p ~/skills-shared

# ZeroClaw 使用该目录
rm -rf ~/.zeroclaw/workspace/skills
ln -s ~/skills-shared ~/.zeroclaw/workspace/skills

# Cursor 用户级 skills 使用同一目录（会覆盖原有 ~/.cursor/skills）
mv ~/.cursor/skills ~/.cursor/skills.bak  # 可选备份
ln -s ~/skills-shared ~/.cursor/skills
```

之后所有技能只维护在 `~/skills-shared/`，两边都从同一处读。

---

## 安装新 skill 时

- **做法一**：在仓库里把 skill 放到 `.cursor/skills/<skill-name>/`（含 SKILL.md），git 提交即可；ZeroClaw 无需再执行 install。
- **做法二**：把 skill 放到 `~/skills-shared/<skill-name>/`；或用 `zeroclaw skills install <url>` 安装到 `~/.zeroclaw/workspace/skills`（即 `~/skills-shared`）。

两种做法下，**都不要**在「被链接的目录」里再建一层 `skills` 子目录，否则 ZeroClaw 会到 `.../skills/skills/` 找 skill，对不上。
