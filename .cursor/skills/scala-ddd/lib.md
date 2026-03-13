---
alwaysApply: false
---
# 使用方式与原则
- 适用范围：不仅限本项目，面向 CLI、服务端、数据处理、云基础设施等多场景。
- 单一推荐：同类功能只提供一个“首选库”，确保一致与收敛；如需偏离，必须在设计文档中写明理由与影响评估。
- 与 `docgen.mdc`、`codegen.mdc`、`taskgen.mdc` 联动：
  - 在设计文档记录“库选型”与目录落点（tree）。
  - 代码实现遵循 DDD 分层与 DI。
  - 测试与运行遵循 Make 门禁。

# 首选库清单（按功能单一推荐）
- 配置聚合：`koanf`
- 环境变量映射：`caarlos0/env`
- 依赖注入：`samber/do`
- 结构化日志：`log/slog`（标准库）
- 集合/函数式工具：`samber/lo`
- 代数数据类型（Option/Result）：`samber/mo`
- 数据校验：`go-playground/validator/v10`
- 并发任务聚合：`golang.org/x/sync/errgroup`
- 并发限流：`golang.org/x/sync/semaphore`
- 速率限制：`golang.org/x/time/rate`
- 错误聚合：`hashicorp/go-multierror`
- AWS SDK：`aws-sdk-go-v2`
- ORM：`gorm`
- 数据迁移：`golang-migrate/migrate`
- 本地缓存：`dgraph-io/ristretto`
- LRU 缓存：`hashicorp/golang-lru`
- CLI 框架：`spf13/cobra`
- HTTP 路由：`go-chi/chi`
- HTTP 客户端（便捷封装）：`go-resty/resty`
- 测试断言：`stretchr/testify`
- 接口 Mock：`golang/mock`
- 集成测试容器：`testcontainers/testcontainers-go`
- 指标：`prometheus/client_golang`
- 追踪：`open-telemetry/opentelemetry-go`
- JSON 序列化：`encoding/json`
- 文件系统抽象：`spf13/afero`
- 任务调度：`robfig/cron/v3`
- UUID：`google/uuid`
 - WebSocket：`nhooyr/websocket`
 - gRPC：`google.golang.org/grpc`
 - GraphQL：`github.com/99designs/gqlgen`
 - Protocol Buffers：`google.golang.org/protobuf`
 - Feature Flag：`github.com/thomaspoignant/go-feature-flag`
 - 任务队列：`github.com/hibiken/asynq`
 - 消息总线/事件：`github.com/ThreeDotsLabs/watermill`
 - 嵌入式 KV 存储：`github.com/dgraph-io/badger/v4`

# 场景化建议（多场景适用）
- CLI 收集器/批处理：
  - 配置：`koanf` + `caarlos0/env`；日志：`slog`
  - 并发：`errgroup` + `semaphore` + `rate`；错误：`multierror`
  - 缓存：`ristretto`；DI：`samber/do`
- 服务端 API：
  - 路由：`chi`；日志：`slog`；校验：`validator/v10`
  - 观测：`otel` + `prometheus`；HTTP 客户端：`resty`
  - DI：`samber/do`；JSON：`encoding/json`
  - RPC：`grpc`（服务间通信）；GraphQL：`gqlgen`（前端聚合）
  - 异步任务：`asynq`；事件流：`watermill`
- 云基础设施/AWS：
  - SDK：`aws-sdk-go-v2`；并发：`errgroup`；速率限制：`rate`
  - 缓存：`ristretto`；UUID：`google/uuid`
- 数据存储/迁移：
  - ORM：`gorm`；迁移：`migrate`；FS 抽象：`afero`
- 测试与集成：
  - 单测：`testify` + `gomock`；集成：`testcontainers-go`
  - 调度/定时任务：`cron`

# 目录结构落点（DDD 分层）
- `internal/domain`：领域模型与接口（不直接依赖第三方）。
- `internal/application`：应用服务编排（依赖注入接口）。
- `internal/infrastructure`：
  - `external/aws`：`aws-sdk-go-v2` 适配与封装
  - `database`：`gorm` 实现与迁移脚本绑定（迁移在 `scripts/`）
  - `di`：`samber/do` 容器与 Provider 注册
  - `assets`：缓存（`ristretto`）、HTTP 客户端（`resty`）、FS 抽象（`afero`）
- `cmd/main/...`：入口、配置加载、DI 初始化、应用启动
- `cmd/integration_test` 或 `cmd/tests`：集成与端到端测试入口

# 集成规范与示例
- DI 装配（伪代码）
```go
// internal/infrastructure/di/container.go
func NewContainer(cfg Config) *do.Container {
  c := do.New()
  do.Provide(c, NewConfigProvider(cfg))
  do.Provide(c, NewLoggerProvider())
  do.Provide(c, NewTracerProvider())
  do.Provide(c, NewAWSProvider(cfg))
  do.Provide(c, NewDBProvider(cfg))
  do.Provide(c, NewHTTPClientProvider())
  do.Provide(c, NewAppServiceProvider())
  return c
}
```

- Make 门禁
  - `make build && make test` 必须通过；涉及集成更改需通过 `make integration`
  - 集成测试依赖用 `testcontainers-go` 管控生命周期；配置通过 `ENV_FILE` 或 `config.yaml`

# 选型原则（专业且优雅）
- 贴合领域语言与实际需求，优先简洁与可维护；避免过度工程化。
- 看重社区与维护：稳定发行、文档质量、兼容性（Go 版本/依赖）。
- 与现有栈契合：优先与 DDD、`samber/do`、Make 流程兼容的库。
- 命名与接口设计要专业且优雅：表达职责与意图，不泄露实现细节。

# 测试策略
- 单元测试：表驱动、mock 接口、`testdata` 输入样例；覆盖正常/边界/异常。
- 集成测试：容器化依赖、端到端用例、可观测性校验（日志/指标/追踪）。
- 覆盖率：领域与应用关键路径 ≥ 80%；新模块至少一类测试。

# 许可与体量
- 选型需符合项目许可要求；避免引入体量过大且价值有限的库。
- 关注二次依赖树体量；必要时通过适配封装降低上层耦合。

# 更新与维护
- 在设计文档记录库的版本与用途；升级需验证兼容性与性能影响。
- 若替换库，必须更新对应适配层与文档，并在 TODO 中按“每 5 项”规则更新进度。