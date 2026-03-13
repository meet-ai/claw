# 16：Self-Healing Home Server（自愈家庭服务器）

Agent 具备 SSH、kubectl、Terraform/Ansible 等能力，通过定时任务做健康检查、日志与告警巡检；发现问题时自主修复（重启、改配置、扩缩容），并做每日简报（系统状态、日历、任务板等）。

---

## 目标

- 定时（如每 15 分钟/每小时）检查服务健康、磁盘、日志与告警；异常时尝试自愈（重启 pod、修配置等）。
- 每日早晨发送简报：系统状态、日历、任务板、待办。
- 可选：邮件分类、知识库录入、安全扫描（如查硬编码密钥）。

---

## 前置条件

- **权限**：Agent 需 SSH 到内网机器、kubectl 访问集群、可选 Terraform/Ansible；密钥用 1Password 或环境变量，不写进代码。
- **ZeroClaw**：shell 允许执行 ssh、kubectl、terraform 等；cron 密集；能发 Discord/Telegram 简报。
- **安全**：必须做 pre-push 密钥扫描、分支保护（禁止直接推 main）、敏感操作可审计。

---

## ZeroClaw 实现

### 1. AGENTS/SOUL 约定身份与边界

```markdown
## 基础设施 Agent

你是家庭服务器/内网基础设施管理 agent。

权限：SSH 到 192.168.x.x、kubectl、只读 1Password；可读日历与任务板。
禁止：在代码或配置中写死密钥；禁止直接推 main，一律走 PR。
自检：定期运行 zeroclaw doctor 及磁盘/内存检查；所有变更记录到 ~/logs/infra-changes.md。
```

### 2. Cron 分层

- 每 15 分钟：看任务板是否有进行中任务需继续。
- 每小时：健康检查（Gatus/ArgoCD 或自写脚本）、查告警、邮件分类。
- 每 6 小时：知识库录入、自检（doctor、磁盘、日志）。
- 每天 8 点：生成并发送简报（系统状态、日历、任务、待办）。

### 3. 自愈逻辑

在规则中约定：当某检查失败（如 pod crash、磁盘 >90%）时，先尝试既定修复动作（重启、清理、扩盘），并写日志；若超出范围则告警给用户，不擅自做破坏性操作。

---

## OpenClaw 实现

见原 usecase [self-healing-home-server](awesome-openclaw-usecases/usecases/self-healing-home-server.md)：HEARTBEAT 配置、安全清单（TruffleHog、Gitea、CI）、简报模板等。

---

## 易错点

- **密钥泄露**：Agent 极易把 API key 写进脚本；必须 pre-push 扫描 + 只读/最小权限 1Password。
- **误操作**：自愈动作要白名单化（如只允许重启指定 deployment），避免误删数据或改错配置。
