# 29：Health Symptom Tracker（健康与症状追踪）

在指定 Telegram topic 记录饮食与症状，agent 解析后写入日志文件；每日多次提醒打卡；每周分析日志找规律（如食物与症状关联），结果发回该 topic。

---

## 目标

- 用户在「health-tracker」topic 发饮食/症状 → agent 解析并追加到 health-log.md（带时间戳）。
- 每日 8:00/13:00/19:00 发提醒（如「记录早餐」「记录午餐」「记录晚餐与症状」）。
- 每周日分析过去一周日志，输出可能关联与建议，发到同一 topic。

---

## 前置条件

- **OpenClaw**：Telegram topic、cron、文件写权限。
- **ZeroClaw**：Discord 或等价 channel、cron、写 workspace 下 health-log.md。

---

## ZeroClaw 实现

约定专用 channel 或关键词（如「健康」）：用户发内容时 agent 解析饮食/症状并追加到 health-log.md。Cron 每日三次发提醒；每周日 cron 触发 agent 读 health-log 做周度分析并回复。SOUL 中约定日志路径与提醒文案。

---

## OpenClaw 实现

见 [health-symptom-tracker](awesome-openclaw-usecases/usecases/health-symptom-tracker.md)。

---

## 易错点

- **非医疗建议**：分析结果仅作参考，明确声明不替代医生。
- **隐私**：日志含健康数据，仅存本地或可信存储。
