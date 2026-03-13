---
alwaysApply: false
---
# DDD 事件驱动架构：事件定义与依赖管理（Go + Channel 实现）

## 1. 概述

在基于 DDD 和事件驱动的架构中，合理的事件定义位置和依赖管理是保持服务独立性和可维护性的关键。本文档基于项目实际代码结构，结合 Go 的 Channel 机制，总结了事件定义的最佳实践，以及如何避免服务间的过度依赖。

**核心优势**：
- ✅ **完全解耦**：领域间只通过事件通信
- ✅ **异步处理**：不阻塞主业务流程
- ✅ **可扩展性**：轻松添加新的事件处理器
- ✅ **可测试性**：可以 mock 事件进行测试
- ✅ **易于监控**：事件流清晰可见

## 2. 事件定义的分层架构

### 2.1 三层事件模型

我们采用三层事件模型来平衡类型安全与解耦需求：

```
├── 领域层 (Domain Layer)         - 领域事件，表达领域概念
├── 应用层 (Application Layer)    - 集成事件，跨边界通信（可选）
└── 基础设施层 (Infrastructure)   - 事件总线实现（基于 Channel）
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
    │       └── bus_impl.go          # 事件总线实现（基于 Channel）
    └── shared/
        └── events/                  # 共享基础设施事件处理器
            └── ui_event_handler.go
```

## 4. 核心实现：基于 Channel 的事件总线

### 4.1 事件总线接口定义

**位置**：`internal/domain/agent/shared/events/bus.go`

```go
package events

import (
    "context"
    "time"
)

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
    // eventType: 事件类型
    // handler: 要取消订阅的处理器
    Unsubscribe(eventType string, handler EventHandler) error
    
    // SubscribeChannel 订阅事件并返回 Channel（可选，用于高级场景）
    // 返回一个只读 Channel，用于接收事件
    SubscribeChannel(eventType string) (<-chan DomainEvent, error)
}

// EventHandler 事件处理器接口
// 所有事件处理器都必须实现此接口
type EventHandler interface {
    // Handle 处理事件
    // ctx: 上下文
    // event: 领域事件
    // 返回错误时，事件总线会记录错误但不会中断其他处理器的执行
    Handle(ctx context.Context, event DomainEvent) error
}
```

**设计原则**：
- ✅ 接口定义在共享领域层，供所有模块使用
- ✅ 接口不依赖任何基础设施实现
- ✅ 使用 `context.Context` 传递上下文信息
- ✅ 支持 Channel 订阅（可选，用于高级场景）

### 4.2 基于 Channel 的事件总线实现

**位置**：`internal/infrastructure/{context}/event/bus_impl.go`

#### 方案 A：基于 Channel 的订阅者模式（推荐）

```go
package event

import (
    "context"
    "fmt"
    "sync"
    "time"

    sharedEvents "ghawkeye/internal/domain/agent/shared/events"
    "ghawkeye/internal/infrastructure/logging"
)

// InMemoryEventBus 内存事件总线实现（基于 Channel）
// 使用 Channel 作为事件传递媒介，支持异步非阻塞处理
type InMemoryEventBus struct {
    // subscribers 事件类型 -> 订阅者 Channel 列表的映射
    subscribers map[string][]chan sharedEvents.DomainEvent
    
    // handlers 事件类型 -> 处理器列表的映射（兼容原有接口）
    handlers map[string][]sharedEvents.EventHandler
    
    // mu 保护 subscribers 和 handlers 的读写锁
    mu sync.RWMutex
    
    // bufferSize Channel 缓冲大小（避免阻塞发布者）
    bufferSize int
    
    // logger 日志记录器
    logger logging.Logger
}

// NewInMemoryEventBus 创建内存事件总线
func NewInMemoryEventBus(bufferSize int) *InMemoryEventBus {
    if bufferSize <= 0 {
        bufferSize = 100 // 默认缓冲大小
    }
    
    return &InMemoryEventBus{
        subscribers: make(map[string][]chan sharedEvents.DomainEvent),
        handlers:    make(map[string][]sharedEvents.EventHandler),
        bufferSize:  bufferSize,
        logger:      logging.NewSlogNoOpLogger(),
    }
}

// SetLogger 设置日志记录器
func (b *InMemoryEventBus) SetLogger(logger logging.Logger) {
    b.logger = logger
}

// Publish 发布事件
// 事件会被异步分发给所有订阅了该事件类型的处理器和 Channel
func (b *InMemoryEventBus) Publish(
    ctx context.Context,
    event sharedEvents.DomainEvent,
) error {
    eventType := event.EventType()
    
    b.mu.RLock()
    channels := b.subscribers[eventType]
    handlers := b.handlers[eventType]
    b.mu.RUnlock()
    
    b.logger.Debug("发布事件",
        "event_type", eventType,
        "channel_count", len(channels),
        "handler_count", len(handlers))
    
    // 1. 发送到所有订阅的 Channel（非阻塞）
    for i, ch := range channels {
        select {
        case ch <- event:
            b.logger.Debug("事件已发送到 Channel",
                "event_type", eventType,
                "channel_index", i)
        case <-ctx.Done():
            return ctx.Err()
        default:
            // Channel 满，记录警告但不阻塞
            b.logger.Warn("Channel 已满，事件被丢弃",
                "event_type", eventType,
                "channel_index", i)
        }
    }
    
    // 2. 调用所有注册的处理器（异步，不阻塞）
    for i, handler := range handlers {
        handler := handler // 避免闭包问题
        go func(h sharedEvents.EventHandler, idx int) {
            if err := h.Handle(ctx, event); err != nil {
                b.logger.Warn("事件处理失败",
                    "error", err,
                    "event_type", eventType,
                    "handler_index", idx)
            } else {
                b.logger.Debug("事件处理成功",
                    "event_type", eventType,
                    "handler_index", idx)
            }
        }(handler, i)
    }
    
    return nil
}

// Subscribe 订阅事件（使用处理器接口）
func (b *InMemoryEventBus) Subscribe(
    eventType string,
    handler sharedEvents.EventHandler,
) error {
    if handler == nil {
        return nil
    }
    
    b.mu.Lock()
    defer b.mu.Unlock()
    
    // 检查是否已存在（避免重复订阅）
    for _, h := range b.handlers[eventType] {
        if h == handler {
            return nil // 已存在，不重复添加
        }
    }
    
    b.handlers[eventType] = append(b.handlers[eventType], handler)
    b.logger.Debug("已订阅事件（处理器）",
        "event_type", eventType,
        "handler_count", len(b.handlers[eventType]))
    
    return nil
}

// SubscribeChannel 订阅事件并返回 Channel
// 返回一个只读 Channel，用于接收事件
func (b *InMemoryEventBus) SubscribeChannel(
    eventType string,
) (<-chan sharedEvents.DomainEvent, error) {
    b.mu.Lock()
    defer b.mu.Unlock()
    
    ch := make(chan sharedEvents.DomainEvent, b.bufferSize)
    b.subscribers[eventType] = append(b.subscribers[eventType], ch)
    
    b.logger.Debug("已订阅事件（Channel）",
        "event_type", eventType,
        "channel_count", len(b.subscribers[eventType]))
    
    return ch, nil
}

// Unsubscribe 取消订阅
func (b *InMemoryEventBus) Unsubscribe(
    eventType string,
    handler sharedEvents.EventHandler,
) error {
    if handler == nil {
        return nil
    }
    
    b.mu.Lock()
    defer b.mu.Unlock()
    
    handlers := b.handlers[eventType]
    for i, h := range handlers {
        if h == handler {
            b.handlers[eventType] = append(handlers[:i], handlers[i+1:]...)
            b.logger.Debug("已取消订阅",
                "event_type", eventType,
                "remaining_handlers", len(b.handlers[eventType]))
            return nil
        }
    }
    
    return nil
}

// GetHandlerCount 获取指定事件类型的处理器数量（用于测试）
func (b *InMemoryEventBus) GetHandlerCount(eventType string) int {
    b.mu.RLock()
    defer b.mu.RUnlock()
    return len(b.handlers[eventType])
}

// GetChannelCount 获取指定事件类型的 Channel 数量（用于测试）
func (b *InMemoryEventBus) GetChannelCount(eventType string) int {
    b.mu.RLock()
    defer b.mu.RUnlock()
    return len(b.subscribers[eventType])
}
```

#### 方案 B：类型安全的 Channel 订阅（高级）

```go
// TypedEventChannel 类型安全的 Channel 包装器
type TypedEventChannel[T sharedEvents.DomainEvent] struct {
    ch <-chan sharedEvents.DomainEvent
    out chan T
}

// SubscribeTyped 订阅事件并返回类型安全的 Channel
func SubscribeTyped[T sharedEvents.DomainEvent](
    bus *InMemoryEventBus,
    eventType string,
) (<-chan T, error) {
    rawCh, err := bus.SubscribeChannel(eventType)
    if err != nil {
        return nil, err
    }
    
    typedCh := make(chan T, bus.bufferSize)
    
    go func() {
        defer close(typedCh)
        for raw := range rawCh {
            if typed, ok := raw.(T); ok {
                select {
                case typedCh <- typed:
                default:
                    // Channel 满，记录警告
                    bus.logger.Warn("类型化 Channel 已满，事件被丢弃",
                        "event_type", eventType)
                }
            }
        }
    }()
    
    return typedCh, nil
}

// 使用示例
// orderCh, _ := SubscribeTyped[*events.OrderCreated](eventBus, "OrderCreated")
// for event := range orderCh {
//     // event 已经是 *events.OrderCreated 类型，无需类型断言
//     fmt.Println(event.OrderID)
// }
```

### 4.3 领域事件定义

**位置**：`internal/domain/agent/shared/events/node_execution.go`

```go
package events

import (
    "context"
    "fmt"
    "time"

    todoDomain "ghawkeye/internal/domain/agent/todolist/task"
)

// 节点执行事件类型常量
const (
    EventTypeNodeExecutionRequested = "graph.node.execution.requested"
    EventTypeNodeExecutionCompleted = "graph.node.execution.completed"
)

// NodeExecutionRequestedEvent 节点执行请求事件
type NodeExecutionRequestedEvent struct {
    eventID   string
    requestID string
    nodeID    string
    node      interface{} // 使用 interface{} 避免循环依赖
    ctx       context.Context
    timestamp time.Time
}

// NewNodeExecutionRequestedEvent 创建节点执行请求事件
func NewNodeExecutionRequestedEvent(
    ctx context.Context,
    requestID, nodeID string,
    node interface{},
) *NodeExecutionRequestedEvent {
    return &NodeExecutionRequestedEvent{
        eventID:   generateEventID(),
        requestID: requestID,
        nodeID:    nodeID,
        node:      node,
        ctx:       ctx,
        timestamp: time.Now(),
    }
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

// RequestID 返回请求ID
func (e *NodeExecutionRequestedEvent) RequestID() string {
    return e.requestID
}

// NodeID 返回节点ID
func (e *NodeExecutionRequestedEvent) NodeID() string {
    return e.nodeID
}

// Node 返回节点对象
func (e *NodeExecutionRequestedEvent) Node() interface{} {
    return e.node
}

// generateEventID 生成事件ID
func generateEventID() string {
    return fmt.Sprintf("evt-%d", time.Now().UnixNano())
}
```

## 5. 事件发布与订阅流程

### 5.1 完整工作流程

```
1. 领域层产生事件
   ↓
2. 应用层/基础设施层发布事件
   ↓
3. 事件总线分发事件（通过 Channel 或直接调用处理器）
   ↓
4. 事件处理器处理事件（异步，不阻塞）
```

### 5.2 代码示例

#### 方式 1：使用处理器接口（推荐，简单场景）

```go
// 在应用服务中发布事件
func (s *GraphService) ExecuteNode(ctx context.Context, nodeID string) error {
    // 1. 执行业务逻辑
    result, err := s.executeNodeLogic(ctx, nodeID)
    if err != nil {
        return err
    }
    
    // 2. 创建并发布事件
    event := events.NewNodeExecutionCompletedEvent(
        ctx,
        requestID,
        nodeID,
        result,
        nil,
    )
    
    // 发布事件（异步，不阻塞）
    if err := s.eventBus.Publish(ctx, event); err != nil {
        s.logger.Warn("发布事件失败", "error", err)
        // 不中断业务流程
    }
    
    return nil
}

// 在 DI 容器中注册事件处理器
func SetupEventHandlers(eventBus sharedEvents.EventBus) {
    // 创建事件处理器
    uiHandler := sharedUIEvents.NewUIEventHandler(...)
    
    // 订阅事件
    eventBus.Subscribe("NodeStateChanged", uiHandler)
    eventBus.Subscribe("TaskExecuted", uiHandler)
    eventBus.Subscribe("TODOListStateChanged", uiHandler)
}
```

#### 方式 2：使用 Channel 订阅（推荐，复杂场景）

```go
// 事件处理器使用 Channel 订阅
type OrderCreatedHandler struct {
    notificationService NotificationService
    inventoryService   InventoryService
    eventBus           sharedEvents.EventBus
    ctx                context.Context
}

// Start 启动事件处理器
func (h *OrderCreatedHandler) Start(ctx context.Context) error {
    // 订阅事件 Channel
    ch, err := h.eventBus.SubscribeChannel("OrderCreated")
    if err != nil {
        return err
    }
    
    // 启动 goroutine 处理事件
    go func() {
        for {
            select {
            case event := <-ch:
                if e, ok := event.(*events.OrderCreated); ok {
                    h.handleOrderCreated(ctx, e)
                }
            case <-ctx.Done():
                return
            }
        }
    }()
    
    return nil
}

func (h *OrderCreatedHandler) handleOrderCreated(
    ctx context.Context,
    event *events.OrderCreated,
) {
    // 1. 发送通知（异步）
    go h.notificationService.SendOrderConfirmation(
        ctx,
        event.CustomerID,
        event.OrderID,
    )
    
    // 2. 更新库存（异步）
    go h.inventoryService.ReserveItems(
        ctx,
        event.OrderID,
        event.Items,
    )
}
```

#### 方式 3：类型安全的 Channel 订阅（高级）

```go
// 使用类型安全的 Channel
func (h *OrderCreatedHandler) StartTyped(ctx context.Context) error {
    // 订阅类型安全的事件 Channel
    orderCh, err := SubscribeTyped[*events.OrderCreated](
        h.eventBus.(*InMemoryEventBus),
        "OrderCreated",
    )
    if err != nil {
        return err
    }
    
    go func() {
        for {
            select {
            case event := <-orderCh:
                // event 已经是 *events.OrderCreated 类型，无需类型断言
                h.handleOrderCreated(ctx, event)
            case <-ctx.Done():
                return
            }
        }
    }()
    
    return nil
}
```

## 6. 高级模式与最佳实践

### 6.1 带重试机制的事件处理器

```go
// ResilientEventHandler 带重试机制的事件处理器
type ResilientEventHandler struct {
    eventBus    sharedEvents.EventBus
    maxRetries  int
    retryDelay  time.Duration
    logger      logging.Logger
}

// ConsumeWithRetry 带重试机制的事件消费
func (h *ResilientEventHandler) ConsumeWithRetry(
    ctx context.Context,
    eventType string,
    handler func(context.Context, sharedEvents.DomainEvent) error,
) error {
    ch, err := h.eventBus.SubscribeChannel(eventType)
    if err != nil {
        return err
    }
    
    go func() {
        for {
            select {
            case event := <-ch:
                // 重试逻辑
                for attempt := 0; attempt <= h.maxRetries; attempt++ {
                    err := handler(ctx, event)
                    if err == nil {
                        h.logger.Debug("事件处理成功",
                            "event_type", eventType,
                            "attempt", attempt+1)
                        break
                    }
                    
                    if attempt < h.maxRetries {
                        delay := h.retryDelay * time.Duration(attempt+1)
                        h.logger.Warn("事件处理失败，准备重试",
                            "event_type", eventType,
                            "attempt", attempt+1,
                            "max_retries", h.maxRetries,
                            "retry_delay", delay,
                            "error", err)
                        time.Sleep(delay)
                    } else {
                        h.logger.Error("事件处理最终失败",
                            "event_type", eventType,
                            "max_retries", h.maxRetries,
                            "error", err)
                        // 可以发送到死信队列
                    }
                }
            case <-ctx.Done():
                return
            }
        }
    }()
    
    return nil
}
```

### 6.2 Saga 协调器模式

```go
// OrderSaga 订单 Saga 协调器
// 用于协调跨多个领域的业务流程
type OrderSaga struct {
    eventBus           sharedEvents.EventBus
    orderService       OrderService
    paymentService     PaymentService
    inventoryService   InventoryService
    logger             logging.Logger
}

// Start 启动 Saga 协调器
func (s *OrderSaga) Start(ctx context.Context) error {
    // 订阅多个相关事件
    orderCreatedCh, _ := s.eventBus.SubscribeChannel("OrderCreated")
    paymentProcessedCh, _ := s.eventBus.SubscribeChannel("PaymentProcessed")
    inventoryReservedCh, _ := s.eventBus.SubscribeChannel("InventoryReserved")
    
    go func() {
        for {
            select {
            case event := <-orderCreatedCh:
                if e, ok := event.(*events.OrderCreated); ok {
                    s.handleOrderCreated(ctx, e)
                }
            case event := <-paymentProcessedCh:
                if e, ok := event.(*events.PaymentProcessed); ok {
                    s.handlePaymentProcessed(ctx, e)
                }
            case event := <-inventoryReservedCh:
                if e, ok := event.(*events.InventoryReserved); ok {
                    s.handleInventoryReserved(ctx, e)
                }
            case <-ctx.Done():
                return
            }
        }
    }()
    
    return nil
}

func (s *OrderSaga) handleOrderCreated(
    ctx context.Context,
    event *events.OrderCreated,
) {
    // 1. 启动支付流程
    s.logger.Info("订单已创建，启动支付流程",
        "order_id", event.OrderID)
    
    paymentEvent := events.NewPaymentRequestedEvent(
        ctx,
        event.OrderID,
        event.Amount,
    )
    s.eventBus.Publish(ctx, paymentEvent)
}

func (s *OrderSaga) handlePaymentProcessed(
    ctx context.Context,
    event *events.PaymentProcessed,
) {
    if event.Success {
        // 支付成功，预留库存
        s.logger.Info("支付成功，预留库存",
            "order_id", event.OrderID)
        
        reserveEvent := events.NewInventoryReservationRequestedEvent(
            ctx,
            event.OrderID,
            event.Items,
        )
        s.eventBus.Publish(ctx, reserveEvent)
    } else {
        // 支付失败，取消订单
        s.logger.Warn("支付失败，取消订单",
            "order_id", event.OrderID)
        
        cancelEvent := events.NewOrderCancelledEvent(
            ctx,
            event.OrderID,
            "支付失败",
        )
        s.eventBus.Publish(ctx, cancelEvent)
    }
}
```

## 7. 依赖注入配置

### 7.1 DI 容器配置

```go
// internal/infrastructure/di/providers/agent/agent_infrastructure.go

// ProvideEventBus 提供事件总线
func ProvideEventBus(i *do.Injector) (sharedEvents.EventBus, error) {
    logger := do.MustInvoke[logging.Logger](i)
    config := do.MustInvoke[config.Config](i)
    
    // 创建内存事件总线（可根据配置选择 Kafka 等）
    bufferSize := config.EventBus.BufferSize
    if bufferSize <= 0 {
        bufferSize = 100 // 默认缓冲大小
    }
    
    eventBus := event.NewInMemoryEventBus(bufferSize)
    eventBus.SetLogger(logger)
    
    return eventBus, nil
}

// ProvideUIEventHandler 提供 UI 事件处理器
func ProvideUIEventHandler(i *do.Injector) (*sharedUIEvents.UIEventHandler, error) {
    eventBus := do.MustInvoke[sharedEvents.EventBus](i)
    logger := do.MustInvoke[logging.Logger](i)
    
    // 创建 UI 事件处理器
    uiHandler := sharedUIEvents.NewUIEventHandler(
        nil, // thinkingStream - 运行时设置
        nil, // todoStream - 运行时设置
        nil, // toolCallStream - 运行时设置
        nil, // resultStream - 运行时设置
    )
    
    // 注册事件订阅
    eventBus.Subscribe("NodeStateChanged", uiHandler)
    eventBus.Subscribe("TaskExecuted", uiHandler)
    eventBus.Subscribe("TODOListStateChanged", uiHandler)
    eventBus.Subscribe("TaskAdded", uiHandler)
    eventBus.Subscribe("SummaryGenerated", uiHandler)
    
    logger.Info("UI 事件处理器已注册",
        "subscribed_events", []string{
            "NodeStateChanged",
            "TaskExecuted",
            "TODOListStateChanged",
            "TaskAdded",
            "SummaryGenerated",
        })
    
    return uiHandler, nil
}
```

## 8. 最佳实践与注意事项

### 8.1 事件定义原则

1. **领域事件私有**：领域事件定义在领域层，不对外暴露
2. **接口共享**：事件总线接口定义在共享领域层
3. **实现隔离**：事件总线实现在基础设施层
4. **避免循环依赖**：使用 `interface{}` 或值对象避免循环依赖
5. **事件不可变**：事件一旦创建，不应被修改

### 8.2 事件命名规范

- **事件类型**：使用点分隔的命名空间，如 `"graph.node.execution.requested"`
- **事件结构体**：使用 `{Action}{Entity}Event` 格式，如 `NodeExecutionRequestedEvent`
- **事件常量**：使用 `EventType{Action}{Entity}` 格式，如 `EventTypeNodeExecutionRequested`

### 8.3 Channel 使用注意事项

**优势**：
- ✅ **顺序保证**：同一 Channel 中的事件按顺序处理
- ✅ **背压控制**：通过缓冲大小控制处理速度
- ✅ **优雅关闭**：通过 `close(channel)` 优雅关闭

**注意事项**：
- ⚠️ **Channel 泄露**：确保在不再使用时关闭 Channel
- ⚠️ **缓冲大小**：根据事件频率合理设置缓冲大小
- ⚠️ **阻塞风险**：使用 `select` 和 `default` 避免阻塞
- ⚠️ **Goroutine 泄露**：确保 goroutine 能够正常退出

### 8.4 错误处理策略

- **发布失败**：记录日志，不中断业务流程
- **处理失败**：记录日志，不中断其他处理器
- **重试机制**：对于关键事件，实现重试机制
- **死信队列**：对于最终失败的事件，发送到死信队列

### 8.5 性能优化建议

1. **批量处理**：对于高频事件，考虑批量处理
2. **异步处理**：所有事件处理都应该是异步的
3. **缓冲大小**：根据事件频率调整 Channel 缓冲大小
4. **监控指标**：记录事件发布和处理的关键指标

## 9. 测试策略

### 9.1 单元测试

```go
// 测试事件发布
func TestEventPublishing(t *testing.T) {
    eventBus := event.NewInMemoryEventBus(10)
    
    // 创建测试处理器
    handler := &TestEventHandler{
        received: make(chan sharedEvents.DomainEvent, 1),
    }
    
    // 订阅事件
    eventBus.Subscribe("test.event", handler)
    
    // 发布事件
    ctx := context.Background()
    event := NewTestEvent(ctx)
    err := eventBus.Publish(ctx, event)
    assert.NoError(t, err)
    
    // 验证处理器被调用
    select {
    case received := <-handler.received:
        assert.Equal(t, event.EventType(), received.EventType())
    case <-time.After(time.Second):
        t.Fatal("事件未在预期时间内被处理")
    }
}

// 测试 Channel 订阅
func TestChannelSubscription(t *testing.T) {
    eventBus := event.NewInMemoryEventBus(10)
    
    // 订阅 Channel
    ch, err := eventBus.SubscribeChannel("test.event")
    assert.NoError(t, err)
    
    // 发布事件
    ctx := context.Background()
    event := NewTestEvent(ctx)
    err = eventBus.Publish(ctx, event)
    assert.NoError(t, err)
    
    // 从 Channel 接收事件
    select {
    case received := <-ch:
        assert.Equal(t, event.EventType(), received.EventType())
    case <-time.After(time.Second):
        t.Fatal("事件未在预期时间内被接收")
    }
}
```

### 9.2 集成测试

```go
// 测试完整的事件流程
func TestEventFlow(t *testing.T) {
    // 1. 创建事件总线
    eventBus := event.NewInMemoryEventBus(100)
    
    // 2. 创建并注册处理器
    handler := NewTestEventHandler()
    eventBus.Subscribe("OrderCreated", handler)
    
    // 3. 发布事件
    ctx := context.Background()
    orderEvent := events.NewOrderCreatedEvent(ctx, "order-123", "customer-456")
    err := eventBus.Publish(ctx, orderEvent)
    assert.NoError(t, err)
    
    // 4. 验证处理结果
    assert.Eventually(t, func() bool {
        return handler.ProcessedCount() > 0
    }, time.Second, time.Millisecond*100)
}
```

## 10. 总结

### 关键要点

1. **事件总线接口**：定义在共享领域层（`internal/domain/agent/shared/events/`）
2. **领域事件**：定义在领域层，使用领域特定类型
3. **事件总线实现**：在基础设施层实现，支持多种实现（内存/Kafka等）
4. **Channel 机制**：使用 Go Channel 实现高效的事件传递
5. **事件处理器**：在基础设施层或应用层实现，处理领域事件
6. **依赖注入**：通过 DI 容器管理事件总线和处理器

### 推荐实践

- ✅ 使用共享领域层定义事件总线接口
- ✅ 领域事件使用领域特定类型
- ✅ 事件处理异步执行，不阻塞发布者
- ✅ 使用 Channel 实现高效的事件传递
- ✅ 错误处理不中断业务流程
- ✅ 通过 DI 容器管理事件订阅关系
- ✅ 实现完善的监控和追踪机制
- ✅ 为关键事件实现重试机制

### 优势总结

通过结合 Go 的 Channel 机制和 DDD 事件驱动架构，我们实现了：

- **完全解耦**：领域间只通过事件通信，无直接依赖
- **高性能**：Channel 机制提供高效的事件传递
- **可扩展**：轻松添加新的事件处理器
- **可测试**：可以 mock 事件进行测试
- **可观测**：事件流清晰可见，易于监控和调试