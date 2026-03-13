---
alwaysApply: false
---
# DDD 事件驱动架构：事件定义与依赖管理

## 1. 概述

在基于 DDD 和事件驱动的架构中，合理的事件定义位置和依赖管理是保持服务独立性和可维护性的关键。本文档基于项目实际代码结构，总结了事件定义的最佳实践，以及如何避免服务间的过度依赖。

## 2. 事件定义的分层架构

### 2.1 三层事件模型

我们采用三层事件模型来平衡类型安全与解耦需求：

```
├── 领域层 (Domain Layer)         - 领域事件，表达领域概念
├── 应用层 (Application Layer)    - 集成事件，跨边界通信（可选）
└── 基础设施层 (Infrastructure)   - 事件总线实现
```

### 2.2 各层职责

| 层级             | 位置                                                                               | 用途                     | 访问范围           |
| ---------------- | ---------------------------------------------------------------------------------- | ------------------------ | ------------------ |
| **领域事件**     | `internal/domain/{context}/events/` 或 `internal/domain/agent/shared/events/`      | 领域内业务逻辑解耦       | 仅限当前服务内部   |
| **事件总线接口** | `internal/domain/agent/shared/events/bus.go`                                       | 事件发布订阅契约         | 跨模块共享         |
| **事件总线实现** | `internal/infrastructure/{context}/event/`                                         | 具体实现（内存/Kafka等） | 基础设施层         |
| **事件处理器**   | `internal/infrastructure/{context}/` 或 `internal/application/{context}/handlers/` | 处理领域事件             | 应用层或基础设施层 |

## 3. 项目实际目录结构

### 3.1 当前实现结构

基于项目实际代码，推荐结构如下：

```
internal/
├── domain/
│   └── agent/
│       ├── shared/
│       │   └── events/              # 共享领域事件和事件总线接口
│       │       ├── bus.go           # EventBus 接口定义
│       │       ├── node_execution.go # 节点执行相关事件
│       │       └── ...
│       └── {context}/               # 特定限界上下文
│           └── events/              # 上下文特定事件（可选）
│               └── event.go
│
├── application/
│   └── {context}/
│       └── handlers/                # 应用层事件处理器（可选）
│           └── event_handler.go
│
└── infrastructure/
    ├── {context}/
    │   └── event/
    │       └── bus_impl.go          # 事件总线实现（内存/Kafka等）
    └── shared/
        └── events/                  # 共享基础设施事件处理器
            └── ui_event_handler.go
```

### 3.2 关键文件说明

#### 领域层：事件总线接口定义

**位置**：`internal/domain/agent/shared/events/bus.go`

```go
// DomainEvent 领域事件接口
// 所有领域事件都必须实现此接口
type DomainEvent interface {
    // EventType 返回事件类型（用于事件路由）
    EventType() string
    
    // OccurredAt 返回事件发生时间
    OccurredAt() time.Time
    
    // Context 返回事件上下文（用于传递 context.Context）
    Context() context.Context
}

// EventBus 事件总线接口（Domain 层）
// 负责事件的发布和订阅，实现应该在 Infrastructure 层
type EventBus interface {
    // Publish 发布事件
    // 事件会被异步分发给所有订阅了该事件类型的处理器
    Publish(ctx context.Context, event DomainEvent) error
    
    // Subscribe 订阅事件
    // eventType: 事件类型（如 "NodeStateChanged"）
    // handler: 事件处理器
    Subscribe(eventType string, handler EventHandler) error
    
    // Unsubscribe 取消订阅
    Unsubscribe(eventType string, handler EventHandler) error
}

// EventHandler 事件处理器接口
type EventHandler interface {
    // Handle 处理事件
    // 返回错误时，事件总线会记录错误但不会中断其他处理器的执行
    Handle(ctx context.Context, event DomainEvent) error
}
```

**设计原则**：
- ✅ 接口定义在共享领域层，供所有模块使用
- ✅ 接口不依赖任何基础设施实现
- ✅ 使用 `context.Context` 传递上下文信息

#### 领域层：领域事件定义

**位置**：`internal/domain/agent/shared/events/node_execution.go`

```go
// NodeExecutionRequestedEvent 节点执行请求事件
type NodeExecutionRequestedEvent struct {
    eventID   string
    requestID string
    nodeID    string
    node      interface{} // 使用 interface{} 避免循环依赖
    ctx       context.Context
    timestamp time.Time
}

// 实现 DomainEvent 接口
func (e *NodeExecutionRequestedEvent) EventType() string {
    return EventTypeNodeExecutionRequested
}

func (e *NodeExecutionRequestedEvent) OccurredAt() time.Time {
    return e.timestamp
}

func (e *NodeExecutionRequestedEvent) Context() context.Context {
    return e.ctx
}
```

**设计原则**：
- ✅ 使用领域特定类型（如 `NodeID`, `RequestID`）
- ✅ 避免循环依赖（使用 `interface{}` 或值对象）
- ✅ 包含业务语义的方法（如 `RequestID()`, `NodeID()`）

#### 基础设施层：事件总线实现

**位置**：`internal/infrastructure/{context}/event/bus_impl.go`

```go
// InMemoryEventBus 内存事件总线实现
type InMemoryEventBus struct {
    handlers map[string][]sharedEvents.EventHandler
    mu       sync.RWMutex
    logger   logging.Logger
}

// 实现 EventBus 接口
func (b *InMemoryEventBus) Publish(
    ctx context.Context,
    event sharedEvents.DomainEvent,
) error {
    eventType := event.EventType()
    // 获取订阅的处理器
    handlers := b.getHandlers(eventType)
    
    // 异步处理事件（避免阻塞发布者）
    for _, handler := range handlers {
        go func(h sharedEvents.EventHandler) {
            if err := h.Handle(ctx, event); err != nil {
                b.logger.Warn("事件处理失败", "error", err)
            }
        }(handler)
    }
    
    return nil
}
```

**设计原则**：
- ✅ 实现领域层定义的 `EventBus` 接口
- ✅ 异步处理事件，不阻塞发布者
- ✅ 错误处理不中断其他处理器

#### 基础设施层：事件处理器

**位置**：`internal/infrastructure/shared/events/ui_event_handler.go`

```go
// UIEventHandler UI 事件处理器
type UIEventHandler struct {
    thinkingStream  io.Writer
    todoStream      io.Writer
    toolCallStream  io.Writer
    resultStream    io.Writer
}

// 实现 EventHandler 接口
func (h *UIEventHandler) Handle(
    ctx context.Context,
    event sharedEvents.DomainEvent,
) error {
    switch e := event.(type) {
    case *NodeStateChangedEvent:
        return h.handleNodeStateChanged(ctx, e)
    case *TaskExecutedEvent:
        return h.handleTaskExecuted(ctx, e)
    default:
        return nil // 忽略未知事件类型
    }
}
```

**设计原则**：
- ✅ 实现 `EventHandler` 接口
- ✅ 使用类型断言处理不同类型的事件
- ✅ 处理失败不影响其他处理器

## 4. 事件发布与订阅流程

### 4.1 完整工作流程

```
1. 领域层产生事件
   ↓
2. 应用层/基础设施层发布事件
   ↓
3. 事件总线分发事件
   ↓
4. 事件处理器处理事件
```

### 4.2 代码示例

#### 步骤 1：领域层产生事件

```go
// 在聚合根或领域服务中
func (g *Graph) ExecuteNode(nodeID string) error {
    // 业务逻辑...
    
    // 创建领域事件
    event := events.NewNodeExecutionRequestedEvent(
        ctx,
        requestID,
        nodeID,
        node,
    )
    
    // 添加到未提交事件列表（由仓储或应用服务发布）
    g.addEvent(event)
    
    return nil
}
```

#### 步骤 2：应用层发布事件

```go
// 在应用服务或仓储中
func (s *GraphService) SaveGraph(ctx context.Context, graph *Graph) error {
    // 保存聚合...
    
    // 发布领域事件
    for _, event := range graph.Events() {
        if err := s.eventBus.Publish(ctx, event); err != nil {
            // 记录错误，但不中断流程
            s.logger.Warn("发布事件失败", "error", err)
        }
    }
    
    // 清空未提交事件
    graph.ClearEvents()
    
    return nil
}
```

#### 步骤 3：事件处理器订阅

```go
// 在 DI 容器或应用启动时
func SetupEventHandlers(eventBus sharedEvents.EventBus) {
    // 创建事件处理器
    uiHandler := sharedUIEvents.NewUIEventHandler(...)
    
    // 订阅事件
    eventBus.Subscribe("NodeStateChanged", uiHandler)
    eventBus.Subscribe("TaskExecuted", uiHandler)
    eventBus.Subscribe("TODOListStateChanged", uiHandler)
}
```

## 5. 依赖注入配置

### 5.1 DI 容器配置

```go
// internal/infrastructure/di/providers/agent/agent_infrastructure.go

// ProvideEventBus 提供事件总线
func ProvideEventBus(i *do.Injector) (sharedEvents.EventBus, error) {
    logger := do.MustInvoke[logging.Logger](i)
    
    // 创建内存事件总线（可根据配置选择 Kafka 等）
    eventBus := event.NewInMemoryEventBus()
    eventBus.SetLogger(logger)
    
    return eventBus, nil
}

// ProvideUIEventHandler 提供 UI 事件处理器
func ProvideUIEventHandler(i *do.Injector) (*sharedUIEvents.UIEventHandler, error) {
    eventBus := do.MustInvoke[sharedEvents.EventBus](i)
    
    // 创建 UI 事件处理器
    uiHandler := sharedUIEvents.NewUIEventHandler(...)
    
    // 注册事件订阅
    eventBus.Subscribe("NodeStateChanged", uiHandler)
    eventBus.Subscribe("TaskExecuted", uiHandler)
    
    return uiHandler, nil
}
```

## 6. 最佳实践

### 6.1 事件定义原则

1. **领域事件私有**：领域事件定义在领域层，不对外暴露
2. **接口共享**：事件总线接口定义在共享领域层
3. **实现隔离**：事件总线实现在基础设施层
4. **避免循环依赖**：使用 `interface{}` 或值对象避免循环依赖

### 6.2 事件命名规范

- **事件类型**：使用点分隔的命名空间，如 `"graph.node.execution.requested"`
- **事件结构体**：使用 `{Action}{Entity}Event` 格式，如 `NodeExecutionRequestedEvent`
- **事件常量**：使用 `EventType{Action}{Entity}` 格式，如 `EventTypeNodeExecutionRequested`

### 6.3 错误处理

- **发布失败**：记录日志，不中断业务流程
- **处理失败**：记录日志，不中断其他处理器
- **异步处理**：事件处理异步执行，避免阻塞发布者

### 6.4 测试策略

```go
// 测试事件发布
func TestEventPublishing(t *testing.T) {
    eventBus := event.NewInMemoryEventBus()
    
    // 创建测试处理器
    handler := &TestEventHandler{}
    eventBus.Subscribe("test.event", handler)
    
    // 发布事件
    event := NewTestEvent(ctx)
    err := eventBus.Publish(ctx, event)
    assert.NoError(t, err)
    
    // 验证处理器被调用
    assert.Eventually(t, func() bool {
        return handler.Called()
    }, time.Second, time.Millisecond*100)
}
```

## 7. 扩展：集成事件（可选）

如果需要跨服务通信，可以引入集成事件层：

```
internal/
├── application/
│   └── integration/
│       └── events/              # 集成事件定义
│           ├── order_created.go
│           └── adapter.go       # 领域事件到集成事件的适配器
```

**集成事件特点**：
- 使用基本类型或 DTO（可序列化）
- 包含版本信息
- 无业务逻辑
- 通过事件总线对外发布

## 8. 总结

### 关键要点

1. **事件总线接口**：定义在共享领域层（`internal/domain/agent/shared/events/`）
2. **领域事件**：定义在领域层，使用领域特定类型
3. **事件总线实现**：在基础设施层实现，支持多种实现（内存/Kafka等）
4. **事件处理器**：在基础设施层或应用层实现，处理领域事件
5. **依赖注入**：通过 DI 容器管理事件总线和处理器

### 推荐实践

- ✅ 使用共享领域层定义事件总线接口
- ✅ 领域事件使用领域特定类型
- ✅ 事件处理异步执行，不阻塞发布者
- ✅ 错误处理不中断业务流程
- ✅ 通过 DI 容器管理事件订阅关系
--