---
alwaysApply: false
---
# Domain 接口数量权衡：何时少用 interface

## 原则
- **接口**：仅当存在**多种可互换实现**（业务多态、技术多实现、测试 mock 需要）时在 domain 定义 Port。
- **不**为「保持 domain 纯净」给每个外部能力都抽一个 Port；可接受适度降低 domain 纯度以减复杂度。

## 推荐做法

### 1. 用门面合并多个 Port
- Domain 需要多份能力（如 LLM + 工具 + Prompt + 规则）时，**优先**在 application 做「能力聚合」：
  - Application 定义并实现一个粗粒度接口（如 `OrderFulfillmentRunner`），内部再依赖 RiskClient、PaymentClient 等具体实现。
  - Domain 只依赖这一**一个**接口，不再持有一串小 Port（RiskClient、PaymentClient、Logger…）。
- 已有多个小 Port 时，可逐步收口：保留「真正会多实现」的 Port，其余合并到 Runner/Facade。

### 2. 单实现可不必抽成 Port
- 若某能力**只有一种实现**且短期不会换（如当前只有一套 LLM、一套存储）：
  - 可让 domain 依赖 **application 提供的接口形态**（由 application 包实现并注入），而不是在 domain 里再定义一份 need。
  - 或 domain 依赖一个 **concrete 能力聚合类型**（如 application 的 ProcessOrder 实现的接口），由 DI 注入，避免 domain 内一堆小 interface。

### 3. 注入函数替代接口（单实现且不宜 domain→infra 时）
- **场景**：单实现、但 domain 不能直接 import infra（易产生 import cycle 或层污染）。
- **做法**：不定义 Port 接口，在 domain（如 shared/needs）定义**函数类型**或**仅含函数字段的结构体**（Funcs），由 infra 在 DI 时把实现塞进去注入。
- **对比**：接口 = 多实现可替换；注入函数 = 能力形态固定，实现通过闭包/方法值注入，domain 不依赖 infra 包。
- **形态**：
  - 单个能力 → 一个 `func(...)(...)` 入参（例：`VerificationChecker` → `func(output string) bool`）。
  - 多个能力 → 一个结构体多个函数字段（例：`TaskSummarizerFuncs`、`EmbeddingServiceFuncs`）。
- **判断**：若「这里会有第二种实现吗？」没有，且 domain 直接依赖 infra 会 cycle → 用注入函数/Funcs。

### 4. Domain 依赖 infra 不必写 adapter
- Domain 需要 infra 能力时，**可直接依赖 infra 包**（具体类型或 infra 提供的接口），无需在 application 再写一层 adapter。
- Adapter 仅在有**多实现/多态/统一入口**等需求时再引入。

### 5. 保留 interface 的典型场景
- 会换实现：多 LLM 提供商、多存储、多消息队列。
- 测试必须 mock：如外部 API、DB、时间。
- 跨聚合/跨边界且该能力确实可能独立替换。

## domain/agent 接口盘点

已全部盘点，清单见 **docs/development/architecture-notes/domain-agent-interfaces-inventory.md**（needs / provides / 内部多态分类，及可删建议）。

**已按「注入函数/Funcs」优化的**：VerificationChecker、TaskSummarizer、TODOKnowledgeConverter、TaskTracer、LLMLogger、EmbeddingService（见 inventory 小结）。

## agent 下可删接口（直接依赖 infra，不必写 adapter）

| Domain 接口                  | 位置                                                            | 唯一实现（infra）                                          | 删除后 domain 直接依赖   |
| ---------------------------- | --------------------------------------------------------------- | ---------------------------------------------------------- | ------------------------ |
| **ToolRegistry**             | nodeexec 重复接口+Adapter 已删，统一用 sharedInfra.ToolRegistry | shared 保留接口，infra 实现                                | -                        |
| **OrderRepository**          | order/needs/repository.go                                      | infrastructure/storage/order_repository.go                 | infra 导出具体类型后依赖 |
| **ExecutionGraphRepository** | （已删）                                                        | 已改为直接依赖 *persistence.MemoryExecutionGraphRepository | -                        |
| **Logger**                   | shared/interfaces (logger)                                      | infrastructure/logging                                     | infra Logger 具体类型    |
| ~~nodeexec.ToolCallService~~ | （已删：接口+adapter 已移除）                                   | -                                                          | -                        |
| **nodeexec.LLMHandler**      | nodeexec                                                        | 实现在 domain/llm，非 infra                                | 不删（domain→domain）    |
| **LLMClient**                | shared/interfaces、llm/needs                                    | infrastructure/llm                                         | 仅一种 LLM 时可删        |
| **EmbeddingService**         | shared/interfaces                                               | infrastructure/agent/externalapis/embedding (qwen)         | 单一实现时可删           |

说明：删接口后 domain import infra 并改用具体类型注入；可同步删 domain 内对应 adapter。

## 判断一句
**“这里会有第二种实现吗？”** 没有 → 优先不抽 Port，或合并到上层门面。
