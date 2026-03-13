---
alwaysApply: false
---
# DDD 领域层重构规则

## 核心原则

**领域层应该保持纯净，专注于业务逻辑，避免过度设计接口。**

---

## 1. 领域层与基础设施层的划分

### 1.1 领域层职责

**领域层应该包含**：
- ✅ **实体（Entities）**：有唯一标识的业务对象
- ✅ **值对象（Value Objects）**：不可变的业务概念
- ✅ **领域服务（Domain Services）**：纯业务逻辑，不依赖外部
- ✅ **领域事件（Domain Events）**：业务事件定义
- ✅ **业务规则/策略（Policies）**：业务规则封装

**领域层不应该包含**：
- ❌ 外部服务接口定义（LLM、数据库、消息队列等）
- ❌ 基础设施概念（Graph、Repository 等接口）
- ❌ 技术实现细节
- ❌ 应用层协调逻辑

### 1.2 基础设施层职责

**基础设施层应该包含**：
- ✅ **适配器（Adapters）**：实现应用层定义的端口接口
- ✅ **仓储实现（Repository Implementations）**：数据持久化
- ✅ **外部服务适配器（External Service Adapters）**：LLM、API 等
- ✅ **技术实现**：所有外部依赖的具体实现

**关键原则**：
- ✅ **适配器必须放在基础设施层**：确保领域层不依赖外部实现
- ✅ **按技术分类组织**：LLM、DB、MessageBus 等，不是按业务模块
- ✅ **实现应用层定义的端口**：接口定义在应用层，实现在基础设施层

---

## 2. 避免领域服务接口过度设计

### 2.1 问题：接口爆炸

**❌ 错误示例**：
```go
// domain/services/planning/
├── plan_generator.go      # PlanGenerator 接口
├── plan_adjuster.go       # PlanAdjuster 接口
├── plan_validator.go      # PlanValidator 接口
├── plan_summarizer.go     # PlanSummarizer 接口
├── context_builder.go     # PlanningContextBuilder 接口
└── graph_service.go       # GraphExecutionService 接口
```

**问题**：
- 每个领域服务都有接口，维护负担大
- 领域层包含基础设施概念（Graph）
- 接口定义过多，增加复杂度

### 2.2 解决方案：简化领域服务

**✅ 正确做法**：
```go
// domain/services/planning/
├── plan_generator.go      # ✅ 直接是具体领域服务类
└── plan_executor.go       # ✅ 直接是具体领域服务类
```

**原则**：
- ✅ **领域服务直接使用具体类**：除非明确有多个实现
- ✅ **纯业务逻辑**：不依赖外部服务
- ✅ **依赖领域对象**：依赖实体、值对象、其他领域服务

**示例**：
```go
// ✅ domain/services/planning/plan_generator.go
// 直接是具体类，无需接口
package planning

type PlanGenerator struct {
    // 依赖领域对象，不是外部服务
    taskDecomposer TaskDecomposer  // 领域对象
    ruleEngine     RuleEngine      // 领域对象
}

func NewPlanGenerator(
    taskDecomposer TaskDecomposer,
    ruleEngine RuleEngine,
) *PlanGenerator {
    return &PlanGenerator{
        taskDecomposer: taskDecomposer,
        ruleEngine:     ruleEngine,
    }
}

func (g *PlanGenerator) Generate(
    goal string,
    context PlanningContext,
) (*Plan, error) {
    // 纯领域逻辑：基于业务规则生成计划
    tasks := g.taskDecomposer.Decompose(goal)
    validatedTasks := g.ruleEngine.Apply(tasks)
    
    return NewPlan(goal, validatedTasks, context), nil
}
```

---

## 3. 接口定义的位置

### 3.1 应用层定义端口（Port）

**✅ 正确做法**：外部依赖的接口在应用层定义

```go
// application/planning/ports/
├── plan_repository.go     # 仓储接口
├── llm_gateway.go         # LLM 网关接口
└── graph_executor.go      # Graph 执行接口
```

**原因**：
- 应用层知道需要什么外部能力
- 领域层不需要知道外部依赖
- 符合依赖倒置原则

### 3.2 领域层定义策略接口（可选）

**✅ 正确做法**：只有真正需要多种实现时才定义接口

```go
// domain/planning/policy.go
package planning

// 只有在明确有多个实现时才定义接口
type TaskDecomposer interface {
    Decompose(goal string) []Task
}

// 具体实现
type SimpleTaskDecomposer struct{}

func (d *SimpleTaskDecomposer) Decompose(goal string) []Task {
    // 简单分解逻辑
}

type LLMTaskDecomposer struct {
    llm LLMService  // 依赖LLM服务（通过应用层注入）
}

func (d *LLMTaskDecomposer) Decompose(goal string) []Task {
    // 使用LLM分解
}
```

**原则**：
- ✅ **策略模式**：多种算法实现同一业务规则
- ✅ **业务规则封装**：接口定义业务能力，不是技术能力
- ❌ **不要为每个服务都定义接口**：除非明确知道会有多个实现

---

## 4. 应用层协调领域服务

### 4.1 应用层职责

**应用层应该**：
- ✅ **协调领域服务**：调用领域服务完成用例
- ✅ **处理外部依赖**：调用 LLM、数据库等外部服务
- ✅ **构建领域上下文**：将外部数据转换为领域对象
- ✅ **定义端口接口**：定义需要的外部服务接口

**示例**：
```go
// application/planning/services/plan_service.go
package application

type PlanService struct {
    // 领域服务（具体类）
    planGenerator domain.PlanGenerator
    
    // 外部服务（接口，定义在应用层）
    llmGateway    LLMGateway
    repo          PlanRepository
}

func (s *PlanService) GeneratePlan(cmd GeneratePlanCommand) (*PlanDTO, error) {
    // 1. 构建领域上下文（应用层职责）
    context := s.buildContext(cmd)
    
    // 2. 调用LLM（外部依赖）
    llmResponse, err := s.llmGateway.GeneratePlan(cmd.Goal)
    if err != nil {
        return nil, err
    }
    
    // 3. 转换为领域对象
    planRequest := domain.NewPlanRequest(llmResponse)
    
    // 4. 执行领域逻辑
    plan, err := s.planGenerator.Generate(planRequest, context)
    if err != nil {
        return nil, err
    }
    
    // 5. 持久化
    if err := s.repo.Save(plan); err != nil {
        return nil, err
    }
    
    return s.toDTO(plan), nil
}
```

---

## 5. 基础设施层实现

### 5.1 按技术分类组织

**✅ 正确做法**：按技术类型组织，不是按业务模块

```
infrastructure/
├── persistence/
│   └── planning/
│       └── plan_repository_impl.go  # 仓储实现
├── gateways/
│   ├── llm/
│   │   ├── openai_adapter.go        # OpenAI 实现
│   │   └── anthropic_adapter.go    # Claude 实现
│   └── graph/
│       └── graph_executor_impl.go   # Graph 执行实现
└── messaging/
    └── event_publisher_impl.go      # 事件发布实现
```

**原则**：
- ✅ **按技术分类**：LLM、DB、MessageBus 等
- ✅ **实现应用层端口**：实现应用层定义的接口
- ❌ **不要按业务模块分类**：避免基础设施层包含业务概念

### 5.2 适配器实现示例

```go
// ✅ infrastructure/gateways/llm/openai_adapter.go
package llm

import "agent/application/planning/ports"

type OpenAIAdapter struct {
    client *openai.Client
    config OpenAIConfig
}

func NewOpenAIAdapter(apiKey string) *OpenAIAdapter {
    return &OpenAIAdapter{
        client: openai.NewClient(apiKey),
    }
}

// 实现应用层定义的接口
func (a *OpenAIAdapter) GeneratePlan(request ports.PlanRequest) (string, error) {
    prompt := a.buildPrompt(request)
    resp, err := a.client.CreateCompletion(prompt)
    if err != nil {
        return "", err
    }
    return resp.Choices[0].Text, nil
}
```

---

## 6. 决策清单：何时需要接口

| 场景                             | 是否加接口 | 位置            | 说明                 |
| -------------------------------- | ---------- | --------------- | -------------------- |
| **外部服务调用**（LLM、DB、API） | ✅ 需要     | 应用层 `ports/` | 隔离外部依赖         |
| **领域策略**（多种算法）         | ⚠️ 可选     | 领域层          | 如果确实需要多种实现 |
| **领域协调服务**                 | ❌ 不需要   | 领域层          | 直接使用具体类       |
| **仓储**                         | ✅ 需要     | 应用层 `ports/` | 数据访问抽象         |
| **事件发布**                     | ✅ 需要     | 应用层 `ports/` | 消息传递抽象         |
| **单一实现的领域服务**           | ❌ 不需要   | 领域层          | 直接使用具体类       |

**判断标准**：
- ✅ **明确有多个实现**：需要接口
- ✅ **需要隔离外部依赖**：需要接口（定义在应用层）
- ✅ **需要支持不同环境**（测试/生产）：需要接口
- ❌ **只有一个实现**：不需要接口
- ❌ **纯领域逻辑**：不需要接口

---

## 7. 利用 Go 的隐式接口特性

### 7.1 测试时创建接口

**✅ 利用 Go 的隐式接口**：测试时直接创建 mock 结构体

```go
// ✅ 测试示例：不需要预定义接口
func TestPlanGenerator(t *testing.T) {
    // 测试时创建mock
    mockDecomposer := struct {
        decomposeFunc func(string) []domain.Task
    }{
        decomposeFunc: func(goal string) []domain.Task {
            return []domain.Task{{Name: "test"}}
        },
    }
    
    generator := planning.NewPlanGenerator(
        mockDecomposer,  // 自动满足接口（如果定义了的话）
        &SimpleRuleEngine{},
    )
    
    // 测试...
}
```

**原则**：
- ✅ **按需定义接口**：在需要时直接定义，不需要预定义所有接口
- ✅ **测试时创建接口**：利用 Go 的特性，测试时直接创建 mock 结构体
- ❌ **不要预定义所有接口**：避免接口爆炸

---

## 8. 目录结构最佳实践

### 8.1 推荐结构

```
internal/modules/agent/
├── domain/
│   └── planning/
│       ├── entities/
│       │   ├── plan.go              # Plan 聚合根
│       │   └── task.go              # Task 值对象
│       ├── services/
│       │   ├── plan_generator.go    # ✅ 直接是具体领域服务
│       │   └── plan_executor.go      # ✅ 直接是具体领域服务
│       ├── events/
│       │   ├── plan_created.go
│       │   ├── plan_executed.go
│       │   └── task_completed.go
│       └── policy.go                # ✅ 业务规则/策略（接口或具体类）
│
├── application/
│   └── planning/
│       ├── commands/               # 命令和命令处理器
│       │   ├── generate_plan.go
│       │   └── execute_plan.go
│       ├── queries/                # 查询和查询处理器
│       │   ├── get_plan_status.go
│       │   └── list_plans.go
│       ├── services/
│       │   ├── plan_service.go     # 应用服务（调用领域服务）
│       │   └── context_builder.go   # 构建领域上下文
│       └── ports/                  # ✅ 应用层定义的端口
│           ├── plan_repository.go  # 仓储接口
│           ├── llm_gateway.go      # LLM 网关接口
│           └── graph_executor.go   # Graph 执行接口
│
└── infrastructure/
    ├── persistence/
    │   └── planning/
    │       └── plan_repository_impl.go  # 仓储实现
    ├── gateways/
    │   ├── llm/
    │   │   ├── openai_adapter.go    # OpenAI 实现
    │   │   └── anthropic_adapter.go # Claude 实现
    │   └── graph/
    │       └── graph_executor_impl.go  # Graph 执行实现
    └── messaging/
        └── event_publisher_impl.go  # 事件发布实现
```

### 8.2 关键原则

1. **领域层**：
   - ✅ 实体、值对象、领域服务（具体类）
   - ✅ 领域事件定义
   - ✅ 业务规则/策略（可选接口）
   - ❌ 不包含外部服务接口

2. **应用层**：
   - ✅ 用例编排（命令、查询）
   - ✅ 应用服务（协调领域服务）
   - ✅ 端口定义（外部依赖接口）
   - ❌ 不包含业务逻辑实现

3. **基础设施层**：
   - ✅ 适配器实现（按技术分类）
   - ✅ 仓储实现
   - ✅ 外部服务适配器
   - ❌ 不包含业务逻辑

---

## 9. 重构检查清单

### 9.1 领域层检查

- [ ] 领域服务是否直接使用具体类？（除非明确有多个实现）
- [ ] 是否移除了不必要的外部服务接口？
- [ ] 领域服务是否只依赖领域对象？
- [ ] 是否移除了基础设施概念（Graph、Repository 等）？

### 9.2 应用层检查

- [ ] 外部依赖接口是否定义在应用层 `ports/`？
- [ ] 应用服务是否协调领域服务和外部服务？
- [ ] 是否通过应用层构建领域上下文？

### 9.3 基础设施层检查

- [ ] 适配器是否按技术分类组织？
- [ ] 是否实现了应用层定义的端口？
- [ ] 是否移除了业务模块分类？

### 9.4 接口设计检查

- [ ] 是否只为真正需要多个实现的服务定义接口？
- [ ] 外部依赖接口是否定义在应用层？
- [ ] 领域服务是否避免接口爆炸？

---

## 10. 总结

### 10.1 核心原则

1. **领域层保持纯净**：只包含业务逻辑，不依赖外部
2. **应用层定义端口**：外部依赖的接口在应用层定义
3. **基础设施按技术分类**：LLM、DB、MessageBus 等
4. **避免接口爆炸**：只为真正需要多个实现的服务定义接口
5. **利用 Go 隐式接口**：测试时按需创建接口

### 10.2 关键决策

- ✅ **适配器必须放在基础设施层**：确保领域层不依赖外部实现
- ✅ **接口定义在应用层**：外部依赖的接口在应用层定义
- ✅ **领域服务使用具体类**：除非明确有多个实现
- ✅ **按技术分类组织基础设施**：不是按业务模块

---

**记住**：领域层应该专注于业务逻辑，而不是实现接口的契约。只有当明确有多个实现、需要隔离外部依赖或需要支持不同环境时，才创建接口。
