# 使用 ProtoActor-Go 实现 DDD 驱动的应用层 Actor

## 目标
在应用层使用 Actor 模式管理有状态的 Domain Service，解除 domain service 之间可能的依赖，只需要关注两边需要的依赖，以及需要传递的 Message 作为公共依赖。

## 核心原则

**Actor 应该在应用层（Application Layer），而非领域层（Domain Layer）**

### 为什么 Actor 在应用层？

1. **领域层保持纯洁**：Domain Service 应该是纯业务逻辑，不依赖任何技术框架（如 `protoactor-go`）
2. **技术实现隔离**：Actor 的消息传递、生命周期管理等是技术实现细节，不应污染领域模型
3. **易于测试**：Domain Service 可以独立进行单元测试，无需 Actor 运行时
4. **灵活替换**：可以替换 Actor 实现，Domain 逻辑保持不变

### 架构模式

```
Domain 层（纯业务）:
├── Entity/Value Object          # 领域实体和值对象
├── Domain Service Interface     # 业务接口定义
└── Domain Service Implementation # 纯业务实现（无 Actor 依赖）

Application 层（编排 + Actor）:
└── Actor                        # Actor 包装 Domain Service
    └── 内部调用 Domain Service

Infrastructure 层:
└── ActorSystem 初始化           # 启动 Actor
```

## 核心概念映射

| DDD 概念              | Actor 模型            | 说明                                    |
| --------------------- | --------------------- | --------------------------------------- |
| Domain Service        | Application Actor     | Actor 在应用层包装 Domain Service       |
| Domain Command        | Message               | 命令作为消息发送给 Actor                |
| Domain Event          | Message               | 领域事件作为消息发送给其他 Actor        |
| Aggregate Root        | Domain Entity         | 聚合根在 Domain 层，Actor 不直接持有     |
| Repository            | Domain Service        | Domain Service 通过 Repository 访问数据 |
| Service Communication | Message Passing       | Actor 间通过消息通信                    |

---

## 何时用 Actor：发现与使用场景

### 使用 Actor 的场景（Actor 单实例 vs 依赖注入）

| 特征 | 用 Actor 单实例 | 用依赖注入 |
|------|-----------------|------------|
| 状态 | 需维护共享/实例状态 | 无状态，每次调用独立 |
| 处理顺序 | 需严格顺序或队列 | 无顺序要求 |
| 并发/隔离 | 高并发、需错误隔离或独立扩展 | 低到中并发、共享资源即可 |
| 生命周期 | 长驻、需管理 | 按需创建销毁 |

**决策**：默认用依赖注入；仅当需要**共享状态、顺序处理、队列、容错隔离**之一时，再考虑 Actor。多数 Domain 能力应为无状态 + DI。

**共享状态若必须在进程内维护，设计成 Actor 比较合适**（顺序处理消息、自然隔离）；否则优先外部存储（DB/Redis）。

### 场景示例（是否共享状态 → 是否用 Actor）

| 场景 | 是聚合根状态还是共享状态？ | 建议 |
|------|----------------------------|------|
| 订单状态、用户余额、购物车 | 聚合根状态（按 orderId/userId 取聚合，各改各的） | 无状态 Domain Service + Repository，不用 Actor |
| 商品库存扣减（多订单并发扣同一 SKU） | 共享状态（同一 SKU 被多请求共写） | 优先 DB 行锁/乐观锁或 Redis 扣减；若必须内存一致可考虑 Actor |
| 全局序号/流水号生成 | 共享状态（单一计数器） | 外部存储（DB sequence/Redis INCR）或单实例 Actor |
| 限流计数（某 key 的请求次数） | 共享状态 | 外部存储（Redis）或 Actor |
| 单例系统配置 | 共享状态 | 配置中心/DB + 缓存，或只读单例 |
| 会话/购物车（按 userId 隔离） | 每用户一个聚合或缓存，非“多路共写同一实例” | 按 ID 取聚合或缓存，无状态 Service 即可 |

### 发现 Actor 场景：从代码上发现共享状态

**聚合根状态 ≠ 共享状态**：有聚合根不意味着有共享状态。聚合根是“每实例一份”、按 ID 访问；共享状态是多个组件/操作读写**同一**状态实例。

**如何从代码上发现共享状态**（类似从 if-else 发现变化点）：

1. **看可变字段的“归属”**：类型上有**可变字段**（map、slice、counter、cache）且方法里**既读又写** → 问：这份状态是按“调用方/聚合 ID”隔离的，还是**所有调用共用一个实例**？若注入的是同一实例且无“按 ID 取不同数据”的路径 → 共享状态嫌疑。
2. **看入参里有没有“所有者”**：方法签名只有“业务参数”（如 productId, quantity），没有“谁在用”的 ID（如 orderId、userId、requestId）→ 若同时写入了类型内部字段，就是在改**跨请求共用的状态** → 共享状态。
3. **看单例/全局**：包级变量、单例、或 DI 里**同一个实现只建一次**且被多处注入 → 若该实现内部有可变状态，就是共享状态。
4. **对比**：若状态**总是先 Load(aggregateId) 再改再 Save**，或方法只依赖入参和返回值、不写类型自己的字段 → 一般是聚合根状态或无状态，非共享。

发现共享状态后：优先改为“按 ID 取聚合/外部存储”；若必须进程内共享，考虑 Actor 或显式锁。

**Domain vs Application vs Infrastructure**：
- **Domain 层**：业务规则和纯业务逻辑，不依赖技术框架
- **Application 层**：Actor 包装 Domain Service，处理并发和状态管理
- **Infrastructure 层**：Actor 运行时初始化，技术实现细节

---

## 项目结构

```
project/
├── domain/
│   ├── user/
│   │   ├── user.go                    # User 实体
│   │   ├── user_service.go            # UserService 接口和纯业务实现
│   │   └── user_repository.go         # UserRepository 接口
│   ├── order/
│   │   ├── order.go
│   │   ├── order_service.go           # OrderService 接口和纯业务实现
│   │   └── order_repository.go
│   └── shared/
│       └── actor/
│           ├── user_messages.go       # User 相关的消息（Commands/Events/Responses）
│           ├── order_messages.go      # Order 相关的消息
│           └── payment_messages.go   # Payment 相关的消息
├── application/
│   ├── user/
│   │   └── user_actor.go              # UserService Actor（包装 Domain Service）
│   └── order/
│       └── order_actor.go             # OrderService Actor
├── infrastructure/
│   ├── actor_system.go                # ActorSystem 初始化
│   └── persistence/
│       └── user_repository_impl.go    # UserRepository 实现
└── main.go
```

**架构说明：**
- **Domain 层**：纯业务逻辑，定义 Domain Service 接口和实现，不依赖 Actor 框架
- **Application 层**：Actor 实现，包装 Domain Service，处理消息传递和并发
- **消息放在 `domain/shared/actor`**: 因为消息是跨服务通信的契约，多个服务可能需要引用相同的消息类型，放在 shared 下可以避免循环依赖
- **Infrastructure 层**：Actor 运行时初始化，Repository 实现等

---

## 步骤 1: 定义 Domain Entity

```go
// domain/user/user.go
package user

import "time"

// User 聚合根
type User struct {
    ID        string
    Email     string
    Name      string
    CreatedAt time.Time
    UpdatedAt time.Time
}

func NewUser(id, email, name string) *User {
    return &User{
        ID:        id,
        Email:     email,
        Name:      name,
        CreatedAt: time.Now(),
        UpdatedAt: time.Now(),
    }
}

func (u *User) UpdateName(name string) {
    u.Name = name
    u.UpdatedAt = time.Now()
}
```

---

## 步骤 2: 定义消息（Commands 和 Events）

**重要**: 消息定义放在 `domain/shared/actor` 下，因为消息是跨服务通信的契约，多个服务可能需要引用相同的消息类型。

```go
// domain/shared/actor/user_messages.go
package actor

import "your-project/domain/user"

// ==================== Commands ====================

// CreateUserCommand 创建用户命令
type CreateUserCommand struct {
    UserID string
    Email  string
    Name   string
}

// UpdateUserNameCommand 更新用户名命令
type UpdateUserNameCommand struct {
    UserID string
    Name   string
}

// GetUserQuery 查询用户
type GetUserQuery struct {
    UserID string
}

// ==================== Responses ====================

// UserResponse 用户响应
type UserResponse struct {
    User  *user.User  // 引用 domain 层的实体
    Error string
}

// UserCreatedResponse 用户创建响应
type UserCreatedResponse struct {
    UserID  string
    Success bool
    Error   string
}

// ==================== Events ====================

// UserCreatedEvent 用户创建事件
type UserCreatedEvent struct {
    UserID string
    Email  string
    Name   string
}

// UserNameUpdatedEvent 用户名更新事件
type UserNameUpdatedEvent struct {
    UserID  string
    OldName string
    NewName string
}
```

**为什么消息放在 `domain/shared/actor` 下？**

1. **跨服务通信**: 消息是服务间通信的契约，OrderService 可能需要发送 UserService 的消息
2. **避免循环依赖**: 如果消息放在各自的 domain 包下，OrderService 引用 user 包的消息会导致循环依赖
3. **统一管理**: 所有 Actor 消息集中管理，便于维护和理解
4. **类型安全**: 消息类型可以被多个服务安全地引用
5. **清晰的职责分离**: 
   - `domain/user/` - 包含 User 实体和 UserService 的业务逻辑
   - `domain/shared/actor/` - 包含所有 Actor 通信的消息定义

**消息文件组织建议：**

- 按领域模块组织：`user_messages.go`, `order_messages.go`, `payment_messages.go`
- 或者按消息类型组织：`commands.go`, `events.go`, `responses.go`
- 推荐按领域模块组织，因为更符合 DDD 的领域划分

---

## 步骤 3: 定义 Domain Service 接口和实现（纯业务逻辑）

```go
// domain/user/user_service.go
package user

import (
    "context"
    "fmt"
)

// UserService Domain Service 接口（纯业务接口）
type UserService interface {
    CreateUser(ctx context.Context, userID, email, name string) (*User, error)
    UpdateUserName(ctx context.Context, userID, name string) (*User, error)
    GetUser(ctx context.Context, userID string) (*User, error)
}

// UserRepository Repository 接口
type UserRepository interface {
    Save(ctx context.Context, user *User) error
    FindByID(ctx context.Context, userID string) (*User, error)
    Exists(ctx context.Context, userID string) (bool, error)
}

// userService Domain Service 实现（纯业务逻辑，无 Actor 依赖）
type userService struct {
    repository UserRepository
}

// NewUserService 创建 UserService（Domain 层）
func NewUserService(repository UserRepository) UserService {
    return &userService{
        repository: repository,
    }
}

// CreateUser 创建用户（纯业务逻辑）
func (s *userService) CreateUser(ctx context.Context, userID, email, name string) (*User, error) {
    // 1. 业务规则验证
    exists, err := s.repository.Exists(ctx, userID)
    if err != nil {
        return nil, fmt.Errorf("检查用户是否存在失败: %w", err)
    }
    if exists {
        return nil, fmt.Errorf("用户已存在: %s", userID)
    }
    
    // 2. 创建聚合根
    user := NewUser(userID, email, name)
    
    // 3. 保存
    if err := s.repository.Save(ctx, user); err != nil {
        return nil, fmt.Errorf("保存用户失败: %w", err)
    }
    
    return user, nil
}

// UpdateUserName 更新用户名（纯业务逻辑）
func (s *userService) UpdateUserName(ctx context.Context, userID, name string) (*User, error) {
    // 1. 查找用户
    user, err := s.repository.FindByID(ctx, userID)
    if err != nil {
        return nil, fmt.Errorf("查找用户失败: %w", err)
    }
    if user == nil {
        return nil, fmt.Errorf("用户不存在: %s", userID)
    }
    
    // 2. 执行领域操作
    user.UpdateName(name)
    
    // 3. 保存
    if err := s.repository.Save(ctx, user); err != nil {
        return nil, fmt.Errorf("保存用户失败: %w", err)
    }
    
    return user, nil
}

// GetUser 获取用户（纯业务逻辑）
func (s *userService) GetUser(ctx context.Context, userID string) (*User, error) {
    user, err := s.repository.FindByID(ctx, userID)
    if err != nil {
        return nil, fmt.Errorf("查找用户失败: %w", err)
    }
    if user == nil {
        return nil, fmt.Errorf("用户不存在: %s", userID)
    }
    return user, nil
}
```

## 步骤 4: 在应用层实现 Actor（包装 Domain Service）

```go
// application/user/user_actor.go
package user

import (
    "context"
    "fmt"
    "log/slog"
    
    "github.com/asynkron/protoactor-go/actor"
    actorMsg "your-project/domain/shared/actor"
    userDomain "your-project/domain/user"
)

// UserActor Application 层 Actor，包装 Domain Service
type UserActor struct {
    // Domain Service（纯业务逻辑）
    service userDomain.UserService
    
    // 其他服务的 PID（用于发送领域事件）
    eventPublisherPID *actor.PID
}

// NewUserActor 创建 UserActor（Application 层）
func NewUserActor(service userDomain.UserService, eventPublisherPID *actor.PID) *UserActor {
    return &UserActor{
        service:           service,
        eventPublisherPID: eventPublisherPID,
    }
}

// Receive 实现 Actor 接口
func (a *UserActor) Receive(ctx actor.Context) {
    switch msg := ctx.Message().(type) {
    // ==================== 生命周期 ====================
    case *actor.Started:
        a.onStarted(ctx)
        
    case *actor.Stopped:
        a.onStopped(ctx)
        
    // ==================== Commands ====================
    case *actorMsg.CreateUserCommand:
        a.handleCreateUser(ctx, msg)
        
    case *actorMsg.UpdateUserNameCommand:
        a.handleUpdateUserName(ctx, msg)
        
    // ==================== Queries ====================
    case *actorMsg.GetUserQuery:
        a.handleGetUser(ctx, msg)
        
    // ==================== 其他消息 ====================
    default:
        ctx.Logger().Warn("Unknown message type", 
            slog.Any("type", fmt.Sprintf("%T", msg)))
    }
}

// ==================== 生命周期处理 ====================

func (a *UserActor) onStarted(ctx actor.Context) {
    ctx.Logger().Info("UserActor started")
}

func (a *UserActor) onStopped(ctx actor.Context) {
    ctx.Logger().Info("UserActor stopped")
}

// ==================== Command Handlers ====================

func (a *UserActor) handleCreateUser(ctx actor.Context, cmd *actorMsg.CreateUserCommand) {
    ctx.Logger().Info("Handling CreateUserCommand", 
        slog.String("userID", cmd.UserID))
    
    // 调用 Domain Service（纯业务逻辑）
    user, err := a.service.CreateUser(context.Background(), cmd.UserID, cmd.Email, cmd.Name)
    if err != nil {
        ctx.Respond(&actorMsg.UserCreatedResponse{
            UserID:  cmd.UserID,
            Success: false,
            Error:   err.Error(),
        })
        return
    }
    
    // 发布领域事件
    if a.eventPublisherPID != nil {
        ctx.Send(a.eventPublisherPID, &actorMsg.UserCreatedEvent{
            UserID: user.ID,
            Email:  user.Email,
            Name:   user.Name,
        })
    }
    
    // 响应
    if ctx.Sender() != nil {
        ctx.Respond(&actorMsg.UserCreatedResponse{
            UserID:  user.ID,
            Success: true,
        })
    }
}

func (a *UserActor) handleUpdateUserName(ctx actor.Context, cmd *actorMsg.UpdateUserNameCommand) {
    ctx.Logger().Info("Handling UpdateUserNameCommand", 
        slog.String("userID", cmd.UserID))
    
    // 调用 Domain Service（纯业务逻辑）
    user, err := a.service.UpdateUserName(context.Background(), cmd.UserID, cmd.Name)
    if err != nil {
        ctx.Respond(&actorMsg.UserResponse{
            Error: err.Error(),
        })
        return
    }
    
    // 发布领域事件
    if a.eventPublisherPID != nil {
        ctx.Send(a.eventPublisherPID, &actorMsg.UserNameUpdatedEvent{
            UserID:  user.ID,
            OldName: "", // 如果需要，可以从 Domain Service 返回
            NewName: user.Name,
        })
    }
    
    // 响应
    if ctx.Sender() != nil {
        ctx.Respond(&actorMsg.UserResponse{
            User: user,
        })
    }
}

// ==================== Query Handlers ====================

func (a *UserActor) handleGetUser(ctx actor.Context, query *actorMsg.GetUserQuery) {
    ctx.Logger().Info("Handling GetUserQuery", 
        slog.String("userID", query.UserID))
    
    // 调用 Domain Service（纯业务逻辑）
    user, err := a.service.GetUser(context.Background(), query.UserID)
    if err != nil {
        ctx.Respond(&actorMsg.UserResponse{
            Error: err.Error(),
        })
        return
    }
    
    ctx.Respond(&actorMsg.UserResponse{
        User: user,
    })
}
```

---

## 步骤 4: 定义 Order 相关消息

```go
// domain/shared/actor/order_messages.go
package actor

import "your-project/domain/order"

// ==================== Commands ====================

// CreateOrderCommand 创建订单命令
type CreateOrderCommand struct {
    OrderID string
    UserID  string
    Items   []order.OrderItem
}

// ==================== Responses ====================

// OrderResponse 订单响应
type OrderResponse struct {
    Order *order.Order
    Error string
}

// OrderCreatedResponse 订单创建响应
type OrderCreatedResponse struct {
    OrderID string
    Success bool
    Error   string
}

// ==================== Events ====================

// OrderCreatedEvent 订单创建事件
type OrderCreatedEvent struct {
    OrderID string
    UserID  string
    Total   float64
}
```

---

## 步骤 5: 实现 Order Service（展示服务间通信）

### 5.1 Domain 层：Order Service 接口和实现

```go
// domain/order/order_service.go
package order

import (
    "context"
    "fmt"
)

// OrderService Domain Service 接口
type OrderService interface {
    CreateOrder(ctx context.Context, orderID, userID string, items []OrderItem) (*Order, error)
    GetOrder(ctx context.Context, orderID string) (*Order, error)
}

// OrderRepository Repository 接口
type OrderRepository interface {
    Save(ctx context.Context, order *Order) error
    FindByID(ctx context.Context, orderID string) (*Order, error)
}

// UserServiceClient 用户服务客户端接口（用于跨服务调用）
type UserServiceClient interface {
    GetUser(ctx context.Context, userID string) (*user.User, error)
}

// orderService Domain Service 实现（纯业务逻辑）
type orderService struct {
    repository      OrderRepository
    userServiceClient UserServiceClient  // 通过接口依赖，不直接依赖 Actor
}

// NewOrderService 创建 OrderService（Domain 层）
func NewOrderService(repository OrderRepository, userServiceClient UserServiceClient) OrderService {
    return &orderService{
        repository:        repository,
        userServiceClient: userServiceClient,
    }
}

// CreateOrder 创建订单（纯业务逻辑）
func (s *orderService) CreateOrder(ctx context.Context, orderID, userID string, items []OrderItem) (*Order, error) {
    // 1. 验证用户存在（通过 UserServiceClient 接口）
    _, err := s.userServiceClient.GetUser(ctx, userID)
    if err != nil {
        return nil, fmt.Errorf("用户不存在: %w", err)
    }
    
    // 2. 创建订单
    order := NewOrder(orderID, userID, items)
    
    // 3. 保存
    if err := s.repository.Save(ctx, order); err != nil {
        return nil, fmt.Errorf("保存订单失败: %w", err)
    }
    
    return order, nil
}

// GetOrder 获取订单（纯业务逻辑）
func (s *orderService) GetOrder(ctx context.Context, orderID string) (*Order, error) {
    order, err := s.repository.FindByID(ctx, orderID)
    if err != nil {
        return nil, fmt.Errorf("查找订单失败: %w", err)
    }
    if order == nil {
        return nil, fmt.Errorf("订单不存在: %s", orderID)
    }
    return order, nil
}
```

### 5.2 Application 层：Order Actor 实现

```go
// application/order/order_actor.go
package order

import (
    "context"
    "fmt"
    "log/slog"
    
    "github.com/asynkron/protoactor-go/actor"
    actorMsg "your-project/domain/shared/actor"
    orderDomain "your-project/domain/order"
)

// OrderActor Application 层 Actor，包装 Domain Service
type OrderActor struct {
    // Domain Service（纯业务逻辑）
    service orderDomain.OrderService
    
    // 其他服务的 PID（用于发送领域事件）
    userServicePID    *actor.PID
    eventPublisherPID *actor.PID
}

// NewOrderActor 创建 OrderActor（Application 层）
func NewOrderActor(
    service orderDomain.OrderService,
    userServicePID *actor.PID,
    eventPublisherPID *actor.PID,
) *OrderActor {
    return &OrderActor{
        service:          service,
        userServicePID:    userServicePID,
        eventPublisherPID: eventPublisherPID,
    }
}

func (a *OrderActor) Receive(ctx actor.Context) {
    switch msg := ctx.Message().(type) {
    case *actor.Started:
        ctx.Logger().Info("OrderActor started")
        
    case *actorMsg.CreateOrderCommand:
        a.handleCreateOrder(ctx, msg)
        
    case *actorMsg.GetOrderQuery:
        a.handleGetOrder(ctx, msg)
        
    // 处理来自 UserService 的响应
    case *actorMsg.UserResponse:
        a.handleUserResponse(ctx, msg)
        
    default:
        ctx.Logger().Warn("Unknown message type", 
            slog.Any("type", fmt.Sprintf("%T", msg)))
    }
}

func (a *OrderActor) handleCreateOrder(ctx actor.Context, cmd *actorMsg.CreateOrderCommand) {
    // 先查询用户（通过 Actor 消息）
    ctx.Request(a.userServicePID, &actorMsg.GetUserQuery{
        UserID:  cmd.UserID,
        OrderID: cmd.OrderID,  // 用于关联请求和响应
    })
    
    // 保存待处理的订单（用于收到用户响应后继续处理）
    // 注意：实际实现中可能需要维护一个待处理订单的 map
}

func (a *OrderActor) handleUserResponse(ctx actor.Context, resp *actorMsg.UserResponse) {
    // 从响应中获取 OrderID（需要在 GetUserQuery 中添加 OrderID 字段）
    // 然后调用 Domain Service 创建订单
    // ...
}

func (s *OrderService) Receive(ctx actor.Context) {
    switch msg := ctx.Message().(type) {
    case *actor.Started:
        ctx.Logger().Info("OrderService started")
        
    case *actorMsg.CreateOrderCommand:
        s.handleCreateOrder(ctx, msg)
        
    case *actorMsg.UserResponse:
        // 收到 UserService 的响应
        s.handleUserResponse(ctx, msg)
        
    case *actor.Stopped:
        ctx.Logger().Info("OrderService stopped")
    }
}

func (s *OrderService) handleCreateOrder(ctx actor.Context, cmd *actorMsg.CreateOrderCommand) {
    ctx.Logger().Info("Handling CreateOrderCommand", 
        slog.String("orderID", cmd.OrderID))
    
    // 保存订单信息（用于后续处理）
    pendingOrder := &Order{
        OrderID: cmd.OrderID,
        UserID:  cmd.UserID,
        Items:   cmd.Items,
    }
    s.orders[cmd.OrderID] = pendingOrder
    
    // 请求 UserService 验证用户是否存在
    ctx.Request(s.userServicePID, &actorMsg.GetUserQuery{
        UserID: cmd.UserID,
    })
    
    // 注意：响应会在 handleUserResponse 中处理
}

func (s *OrderService) handleUserResponse(ctx actor.Context, resp *actorMsg.UserResponse) {
    // 需要知道这是哪个订单的响应
    // 简化版：假设我们保存了最后一个订单
    // 实际应该使用更完善的关联机制
    
    if resp.Error != "" {
        ctx.Logger().Warn("Cannot create order: user not found", 
            slog.String("error", resp.Error))
        return
    }
    
    // 用户存在，完成订单创建
    ctx.Logger().Info("User validated, completing order creation",
        slog.String("userID", resp.User.ID))
    
    // 计算总价
    total := 0.0
    for _, item := range s.orders[resp.User.ID].Items {
        total += item.Price * float64(item.Quantity)
    }
    
    // 更新订单状态
    order := s.orders[resp.User.ID]
    order.Total = total
    order.Status = "created"
    
    ctx.Logger().Info("Order created successfully",
        slog.String("orderID", order.OrderID),
        slog.Float64("total", total))
}
```

---

## 步骤 6: 初始化 ActorSystem 和启动服务

```go
// infrastructure/actor_system.go
package infrastructure

import (
    "github.com/asynkron/protoactor-go/actor"
    actorMsg "your-project/domain/shared/actor"
    userApp "your-project/application/user"
    orderApp "your-project/application/order"
    userDomain "your-project/domain/user"
    orderDomain "your-project/domain/order"
    "your-project/infrastructure/persistence"
)

// ServiceRegistry 服务注册表，保存所有 Application Actor 的 PID
type ServiceRegistry struct {
    UserServicePID    *actor.PID
    OrderServicePID   *actor.PID
    PaymentServicePID *actor.PID
}

// InitializeActorSystem 初始化 ActorSystem 并启动所有 Application Actors
func InitializeActorSystem() (*actor.ActorSystem, *ServiceRegistry, error) {
    // 1. 创建 ActorSystem
    system := actor.NewActorSystem()
    root := system.Root
    
    // 2. 创建 Event Publisher（可选）
    eventPublisherPID := root.Spawn(actor.PropsFromFunc(func(ctx actor.Context) {
        switch msg := ctx.Message().(type) {
        case *actorMsg.UserCreatedEvent:
            ctx.Logger().Info("User created event", 
                ctx.Logger().With("userID", msg.UserID))
        case *actorMsg.UserNameUpdatedEvent:
            ctx.Logger().Info("User name updated event",
                ctx.Logger().With("userID", msg.UserID))
        case *actorMsg.OrderCreatedEvent:
            ctx.Logger().Info("Order created event",
                ctx.Logger().With("orderID", msg.OrderID))
        }
    }))
    
    // 3. 创建 Domain Service（纯业务逻辑）
    userRepository := persistence.NewUserRepository()  // Infrastructure 层实现
    userDomainService := userDomain.NewUserService(userRepository)
    
    // 4. 启动 UserActor（Application 层）
    userServicePID := root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return userApp.NewUserActor(userDomainService, eventPublisherPID)
    }))
    
    // 5. 创建 Order Domain Service（需要 UserServiceClient 适配器）
    orderRepository := persistence.NewOrderRepository()
    userServiceClient := NewUserServiceActorClient(userServicePID)  // 适配器，将 Actor 调用转换为接口调用
    orderDomainService := orderDomain.NewOrderService(orderRepository, userServiceClient)
    
    // 6. 启动 OrderActor（Application 层）
    orderServicePID := root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return orderApp.NewOrderActor(orderDomainService, userServicePID, eventPublisherPID)
    }))
    
    // 7. 创建服务注册表
    registry := &ServiceRegistry{
        UserServicePID:  userServicePID,
        OrderServicePID: orderServicePID,
    }
    
    return system, registry, nil
}

// UserServiceActorClient 适配器：将 Actor 调用转换为 UserServiceClient 接口
type UserServiceActorClient struct {
    pid *actor.PID
}

func NewUserServiceActorClient(pid *actor.PID) userDomain.UserServiceClient {
    return &UserServiceActorClient{pid: pid}
}

func (c *UserServiceActorClient) GetUser(ctx context.Context, userID string) (*userDomain.User, error) {
    // 通过 Actor 消息调用，等待响应
    // 注意：这里需要同步等待 Actor 响应，实际实现可能需要使用 Future 或 Channel
    // ...
    return nil, nil
}
```

---

## 步骤 7: 使用 Domain Services

```go
// main.go
package main

import (
    "fmt"
    "time"
    
    "github.com/asynkron/protoactor-go/actor"
    actorMsg "your-project/domain/shared/actor"  // 导入消息包
    "your-project/infrastructure"
)

func main() {
    // 1. 初始化 ActorSystem 和 Domain Services
    system, registry, err := infrastructure.InitializeActorSystem()
    if err != nil {
        panic(err)
    }
    defer system.Shutdown()
    
    root := system.Root
    
    // 2. 使用 UserService 创建用户
    root.Send(registry.UserServicePID, &actorMsg.CreateUserCommand{
        UserID: "user-1",
        Email:  "alice@example.com",
        Name:   "Alice",
    })
    
    time.Sleep(100 * time.Millisecond)
    
    // 3. 使用 Request-Response 模式查询用户
    root.Request(registry.UserServicePID, &actorMsg.GetUserQuery{
        UserID: "user-1",
    })
    
    // 4. 创建订单（会触发 OrderService 和 UserService 的交互）
    root.Send(registry.OrderServicePID, &actorMsg.CreateOrderCommand{
        OrderID: "order-1",
        UserID:  "user-1",
        Items: []actorMsg.OrderItem{  // 注意：OrderItem 也应该在消息包中定义
            {ProductID: "prod-1", Quantity: 2, Price: 29.99},
        },
    })
    
    time.Sleep(200 * time.Millisecond)
    
    // 5. 优雅关闭
    root.Stop(registry.OrderServicePID)
    root.Stop(registry.UserServicePID)
    
    fmt.Println("Application stopped")
}
```

---

## 步骤 7: 处理请求-响应关联（高级）

如果需要更好地关联请求和响应，可以使用以下模式：

```go
// domain/order/order_service.go (改进版)

import (
    actorMsg "your-project/domain/shared/actor"
)

type OrderService struct {
    orders         map[string]*Order
    userServicePID *actor.PID
    pendingOrders  map[string]*actorMsg.CreateOrderCommand  // 保存待处理的订单
}

func (s *OrderService) handleCreateOrder(ctx actor.Context, cmd *actorMsg.CreateOrderCommand) {
    // 保存待处理的订单
    s.pendingOrders[cmd.OrderID] = cmd
    
    // 在请求消息中包含 OrderID，用于关联
    ctx.Request(s.userServicePID, &actorMsg.GetUserQuery{
        UserID:  cmd.UserID,
        OrderID: cmd.OrderID,  // 添加 OrderID 字段（需要在 GetUserQuery 中定义）
    })
}

func (s *OrderService) handleUserResponse(ctx actor.Context, resp *actorMsg.UserResponse) {
    // 从响应中获取 OrderID
    orderID := resp.OrderID  // 需要在 UserResponse 中添加 OrderID 字段
    
    // 获取对应的订单
    cmd, exists := s.pendingOrders[orderID]
    if !exists {
        return
    }
    
    // 处理响应
    if resp.Error != "" {
        // 处理错误
        return
    }
    
    // 完成订单创建
    // ...
    
    // 清理
    delete(s.pendingOrders, orderID)
}
```

---

## 最佳实践

### 0. 分层原则（最重要）

**Actor 必须在应用层（Application Layer），Domain 层保持纯洁**

```go
// ✅ 正确：Domain 层（纯业务逻辑）
// domain/user/user_service.go
type UserService interface {
    CreateUser(ctx context.Context, userID, email, name string) (*User, error)
}

type userService struct {
    repository UserRepository  // 只依赖接口
}

func (s *userService) CreateUser(ctx context.Context, userID, email, name string) (*User, error) {
    // 纯业务逻辑，无 Actor 依赖
    // ...
}

// ✅ 正确：Application 层（Actor 包装）
// application/user/user_actor.go
type UserActor struct {
    service userDomain.UserService  // 委托给 Domain Service
}

func (a *UserActor) Receive(ctx actor.Context) {
    switch msg := ctx.Message().(type) {
    case *CreateUserCommand:
        // 调用 Domain Service
        user, err := a.service.CreateUser(context.Background(), msg.UserID, msg.Email, msg.Name)
        ctx.Respond(&UserCreatedResponse{...})
    }
}

// ❌ 错误：Domain 层直接实现 Actor
// domain/user/user_service.go
type UserService struct {
    // 依赖 actor.Context，污染 Domain 层
}
func (s *UserService) Receive(ctx actor.Context) { ... }
```

**关键原则**：
1. Domain Service 应该是纯业务逻辑，不依赖任何技术框架
2. Actor 在 Application 层包装 Domain Service
3. Domain 层可以独立测试，无需 Actor 运行时
4. 可以替换 Actor 实现，Domain 逻辑保持不变

### 1. 消息设计

```go
// ✅ 好的设计：消息包含足够的上下文
type CreateOrderCommand struct {
    OrderID string
    UserID  string
    Items   []OrderItem
    RequestID string  // 用于追踪
}

// ❌ 不好的设计：消息缺少上下文
type CreateOrderCommand struct {
    OrderID string  // 缺少 UserID 和 Items
}
```

### 2. 错误处理

```go
// Domain 层：业务规则验证（纯业务逻辑）
func (s *userService) CreateUser(ctx context.Context, userID, email, name string) (*User, error) {
    // 验证
    if email == "" {
        return nil, fmt.Errorf("email is required")
    }
    
    // 业务规则
    exists, err := s.repository.Exists(ctx, userID)
    if err != nil {
        return nil, err
    }
    if exists {
        return nil, fmt.Errorf("user already exists: %s", userID)
    }
    
    // 创建用户
    user := NewUser(userID, email, name)
    if err := s.repository.Save(ctx, user); err != nil {
        return nil, err
    }
    
    return user, nil
}

// Application 层：Actor 错误处理
func (a *UserActor) handleCreateUser(ctx actor.Context, cmd *CreateUserCommand) {
    // 调用 Domain Service
    user, err := a.service.CreateUser(context.Background(), cmd.UserID, cmd.Email, cmd.Name)
    if err != nil {
        ctx.Respond(&UserCreatedResponse{
            Success: false,
            Error:   err.Error(),
        })
        return
    }
    
    // 成功响应
    ctx.Respond(&UserCreatedResponse{
        UserID:  user.ID,
        Success: true,
    })
}
```

### 3. 领域事件发布

```go
// Domain 层：返回领域事件（可选）
func (s *userService) CreateUser(ctx context.Context, userID, email, name string) (*User, *UserCreatedEvent, error) {
    // ... 创建用户 ...
    user := NewUser(userID, email, name)
    
    // 返回领域事件
    event := &UserCreatedEvent{
        UserID:     user.ID,
        Email:      user.Email,
        Name:       user.Name,
        OccurredAt: time.Now(),
    }
    
    return user, event, nil
}

// Application 层：发布领域事件
func (a *UserActor) handleCreateUser(ctx actor.Context, cmd *CreateUserCommand) {
    // 调用 Domain Service
    user, event, err := a.service.CreateUser(context.Background(), cmd.UserID, cmd.Email, cmd.Name)
    if err != nil {
        ctx.Respond(&UserCreatedResponse{Error: err.Error()})
        return
    }
    
    // 发布领域事件（Application 层职责）
    if a.eventPublisherPID != nil && event != nil {
        ctx.Send(a.eventPublisherPID, event)
    }
    
    ctx.Respond(&UserCreatedResponse{UserID: user.ID, Success: true})
}
```

### 4. 状态管理

```go
// Domain 层：通过 Repository 管理状态（纯业务逻辑）
type userService struct {
    repository UserRepository  // 接口，不依赖具体实现
}

func (s *userService) GetUser(ctx context.Context, userID string) (*User, error) {
    // 从 Repository 加载（Domain 层不关心是内存还是数据库）
    user, err := s.repository.FindByID(ctx, userID)
    if err != nil {
        return nil, fmt.Errorf("查找用户失败: %w", err)
    }
    if user == nil {
        return nil, fmt.Errorf("用户不存在: %s", userID)
    }
    return user, nil
}

// Application 层：Actor 委托给 Domain Service
func (a *UserActor) handleGetUser(ctx actor.Context, query *GetUserQuery) {
    // 调用 Domain Service（Domain 层处理状态管理）
    user, err := a.service.GetUser(context.Background(), query.UserID)
    if err != nil {
        ctx.Respond(&UserResponse{Error: err.Error()})
        return
    }
    
    ctx.Respond(&UserResponse{User: user})
}

// Infrastructure 层：Repository 实现（可以是内存、数据库等）
type inMemoryUserRepository struct {
    users map[string]*User
    mutex sync.RWMutex
}

func (r *inMemoryUserRepository) FindByID(ctx context.Context, userID string) (*User, error) {
    r.mutex.RLock()
    defer r.mutex.RUnlock()
    return r.users[userID], nil
}
```

### 5. 服务发现

```go
// 使用 ServiceRegistry 管理服务 PID
type ServiceRegistry struct {
    mu              sync.RWMutex
    services        map[string]*actor.PID
}

func (r *ServiceRegistry) Register(name string, pid *actor.PID) {
    r.mu.Lock()
    defer r.mu.Unlock()
    r.services[name] = pid
}

func (r *ServiceRegistry) Get(name string) (*actor.PID, bool) {
    r.mu.RLock()
    defer r.mu.RUnlock()
    pid, ok := r.services[name]
    return pid, ok
}
```

---

## 完整示例：E-Commerce Domain Services

```go
// 完整的项目结构示例

// domain/user/user_service.go
// domain/order/order_service.go  
// domain/payment/payment_service.go
// infrastructure/actor_system.go
// main.go

// 在 main.go 中：
func main() {
    system, registry, _ := infrastructure.InitializeActorSystem()
    defer system.Shutdown()
    
    root := system.Root
    
    // 创建用户
    root.Send(registry.UserServicePID, &user.CreateUserCommand{
        UserID: "user-1",
        Email:  "alice@example.com",
        Name:   "Alice",
    })
    
    time.Sleep(100 * time.Millisecond)
    
    // 创建订单
    root.Send(registry.OrderServicePID, &order.CreateOrderCommand{
        OrderID: "order-1",
        UserID:  "user-1",
        Items: []order.OrderItem{
            {ProductID: "prod-1", Quantity: 2, Price: 29.99},
        },
    })
    
    time.Sleep(500 * time.Millisecond)
    
    // 关闭
    root.Stop(registry.PaymentServicePID)
    root.Stop(registry.OrderServicePID)
    root.Stop(registry.UserServicePID)
}
```

---

## 总结

使用 ProtoActor-Go 实现 DDD 驱动的应用层 Actor 的关键点：

1. **Actor 在应用层（Application Layer），Domain 层保持纯洁**
   - Domain Service 是纯业务逻辑，不依赖 Actor 框架
   - Application Actor 包装 Domain Service，处理消息传递和并发
   - Infrastructure 层负责 Actor 运行时初始化

2. **分层职责**
   - **Domain 层**：实体、值对象、Domain Service 接口和纯业务实现
   - **Application 层**：Actor 实现，包装 Domain Service，处理消息传递
   - **Infrastructure 层**：ActorSystem 初始化，Repository 实现

3. **使用消息传递实现服务通信**
   - Commands 作为消息发送
   - Events 作为消息发布
   - 使用 Request/Respond 实现请求-响应

4. **利用 Actor 的特性**
   - 消息串行处理（无需加锁）
   - 自动监督和重启
   - 生命周期管理
   - 状态隔离（每个 Session 一个 Actor 实例）

5. **最佳实践**
   - **最重要**：Actor 在应用层，Domain 层保持纯洁
   - 消息包含足够的上下文
   - Domain Service 返回错误，Actor 转换为响应消息
   - 领域事件在 Domain 层生成，Application 层发布
   - 使用 ServiceRegistry 管理服务 PID
   - Domain Service 通过 Repository 接口管理状态，不直接持有状态

---

## Actor 与依赖注入 (DI) 集成

ProtoActor-Go 本身不包含内置的 DI 容器，但可以很好地配合第三方 DI 库使用。我们推荐使用 **samber/do**，它是一个基于泛型的轻量级 DI 库，类型安全且易于使用。

### 使用 samber/do 进行依赖注入

`samber/do` 是一个基于泛型的轻量级 DI 库，类型安全且易于使用。

#### 1.1 安装依赖

```bash
go get -u github.com/samber/do/v2
```

#### 1.2 定义依赖接口和实现

```go
// infrastructure/dependencies.go
package infrastructure

import (
    "go.uber.org/fx"
    "github.com/asynkron/protoactor-go/actor"
)

// NewFxModule 创建 Fx 模块
func NewFxModule() fx.Option {
    return fx.Options(
        // 提供 ActorSystem
        fx.Provide(actor.NewActorSystem),
        
        // 提供 Repositories
        fx.Provide(
            user.NewInMemoryRepository,
            order.NewInMemoryRepository,
        ),
        
        // 提供 EventPublisher
        fx.Provide(NewEventPublisher),
        
        // 提供 Domain Service PIDs
        fx.Provide(
            NewUserServicePID,
            NewOrderServicePID,
        ),
        
        // 提供 ServiceRegistry
        fx.Provide(NewServiceRegistry),
        
        // 启动时初始化
        fx.Invoke(InitializeServices),
    )
}

// NewEventPublisher 创建 EventPublisher
func NewEventPublisher(system *actor.ActorSystem) EventPublisher {
    root := system.Root
    pid := root.Spawn(actor.PropsFromFunc(func(ctx actor.Context) {
        // 事件处理逻辑
    }))
    return &eventPublisherImpl{pid: pid, system: system}
}

// NewUserServicePID 创建 UserService PID
func NewUserServicePID(
    system *actor.ActorSystem,
    repo user.Repository,
    publisher EventPublisher,
) *actor.PID {
    root := system.Root
    return root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return user.NewUserServiceWithDI(repo, publisher)
    }))
}

// NewOrderServicePID 创建 OrderService PID
func NewOrderServicePID(
    system *actor.ActorSystem,
    repo order.Repository,
    userServicePID *actor.PID,
) *actor.PID {
    root := system.Root
    return root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return order.NewOrderServiceWithDI(repo, userServicePID)
    }))
}

// NewServiceRegistry 创建 ServiceRegistry
func NewServiceRegistry(
    userServicePID *actor.PID,
    orderServicePID *actor.PID,
) *ServiceRegistry {
    return &ServiceRegistry{
        UserServicePID:  userServicePID,
        OrderServicePID: orderServicePID,
    }
}

// InitializeServices 初始化服务（可选）
func InitializeServices(registry *ServiceRegistry) {
    // 可以在这里做一些初始化工作
}
```

#### 1.2 在 main.go 中使用

```go
// main.go
package main

import (
    "context"
    "your-project/infrastructure"
    "go.uber.org/fx"
)

func main() {
    fx.New(
        infrastructure.NewFxModule(),
        fx.Invoke(func(registry *infrastructure.ServiceRegistry, system *actor.ActorSystem) {
            // 使用服务
            system.Root.Send(registry.UserServicePID, &user.CreateUserCommand{
                UserID: "user-1",
                Email:  "alice@example.com",
                Name:   "Alice",
            })
        }),
    ).Run()
}
```

---

### 方式 2: 使用 dig（运行时 DI）

dig 是 Uber 提供的另一个运行时 DI 容器。

#### 2.1 使用 dig 容器

```go
// infrastructure/dig.go
package infrastructure

import (
    "go.uber.org/dig"
    "github.com/asynkron/protoactor-go/actor"
)

// BuildContainer 构建 DI 容器
func BuildContainer() (*dig.Container, error) {
    container := dig.New()
    
    // 注册依赖
    if err := container.Provide(actor.NewActorSystem); err != nil {
        return nil, err
    }
    
    if err := container.Provide(user.NewInMemoryRepository); err != nil {
        return nil, err
    }
    
    if err := container.Provide(order.NewInMemoryRepository); err != nil {
        return nil, err
    }
    
    if err := container.Provide(NewEventPublisher); err != nil {
        return nil, err
    }
    
    if err := container.Provide(NewUserServicePID); err != nil {
        return nil, err
    }
    
    if err := container.Provide(NewOrderServicePID); err != nil {
        return nil, err
    }
    
    if err := container.Provide(NewServiceRegistry); err != nil {
        return nil, err
    }
    
    return container, nil
}
```

#### 2.2 使用容器

```go
// main.go
package main

import (
    "your-project/infrastructure"
)

func main() {
    container, err := infrastructure.BuildContainer()
    if err != nil {
        panic(err)
    }
    
    // 获取依赖
    err = container.Invoke(func(
        system *actor.ActorSystem,
        registry *infrastructure.ServiceRegistry,
    ) {
        defer system.Shutdown()
        
        // 使用服务
        system.Root.Send(registry.UserServicePID, &user.CreateUserCommand{
            UserID: "user-1",
            Email:  "alice@example.com",
            Name:   "Alice",
        })
    })
    
    if err != nil {
        panic(err)
    }
}
```

---

### 方式 4: 手动 DI（简单场景）

对于简单的项目，也可以手动管理依赖，不使用 DI 框架：

```go
// infrastructure/actor_system.go
package infrastructure

import (
    "github.com/asynkron/protoactor-go/actor"
)

// Dependencies 手动管理的依赖
type Dependencies struct {
    System          *actor.ActorSystem
    Registry        *ServiceRegistry
    UserRepository  user.Repository
    OrderRepository order.Repository
    EventPublisher  EventPublisher
}

// InitializeActorSystemWithManualDI 手动构建依赖图
func InitializeActorSystemWithManualDI() (*Dependencies, error) {
    // 1. 创建基础依赖
    system := actor.NewActorSystem()
    userRepo := user.NewInMemoryRepository()
    orderRepo := order.NewInMemoryRepository()
    
    // 2. 创建 EventPublisher
    root := system.Root
    eventPublisherPID := root.Spawn(actor.PropsFromFunc(func(ctx actor.Context) {
        // 事件处理
    }))
    eventPublisher := &eventPublisherImpl{pid: eventPublisherPID, system: system}
    
    // 3. 创建 Domain Services（注入依赖）
    userServicePID := root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return user.NewUserServiceWithDI(userRepo, eventPublisher)
    }))
    
    orderServicePID := root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return order.NewOrderServiceWithDI(orderRepo, userServicePID)
    }))
    
    // 4. 创建 ServiceRegistry
    registry := &ServiceRegistry{
        UserServicePID:  userServicePID,
        OrderServicePID: orderServicePID,
    }
    
    return &Dependencies{
        System:          system,
        Registry:        registry,
        UserRepository: userRepo,
        OrderRepository: orderRepo,
        EventPublisher:  eventPublisher,
    }, nil
}
```

---

## DI 集成最佳实践

### 1. 依赖注入的层次

```
┌─────────────────────────────────────┐
│   Infrastructure Layer (DI 容器)    │
│   - ActorSystem                      │
│   - Repositories                     │
│   - EventPublisher                   │
└─────────────────────────────────────┘
           ↓ 注入
┌─────────────────────────────────────┐
│   Domain Layer (Domain Services)     │
│   - UserService                      │
│   - OrderService                     │
└─────────────────────────────────────┘
```

### 2. 依赖注入的原则

- **接口优先**: Domain Service 依赖接口，而不是具体实现
- **构造函数注入**: 通过构造函数注入依赖，而不是字段注入
- **单一职责**: 每个 Provider 函数只负责创建一个对象
- **生命周期管理**: 明确依赖的生命周期（Singleton、Transient 等）

### 3. 测试友好

使用 DI 后，测试时更容易替换依赖：

```go
// 测试时可以使用 Mock Repository
func TestUserService(t *testing.T) {
    mockRepo := &MockUserRepository{}
    mockPublisher := &MockEventPublisher{}
    
    service := user.NewUserServiceWithDI(mockRepo, mockPublisher)
    // 测试...
}
```

#### 1.1 安装依赖

```bash
go get -u github.com/samber/do/v2
```

#### 1.2 定义依赖接口和实现

```go
// infrastructure/dependencies.go
package infrastructure

import (
    "github.com/samber/do/v2"
    "github.com/asynkron/protoactor-go/actor"
    "your-project/domain/user"
    "your-project/domain/order"
)

// Dependencies 包含所有依赖
type Dependencies struct {
    Injector        do.Injector
    ActorSystem     *actor.ActorSystem
    ServiceRegistry *ServiceRegistry
}

// Repository 接口定义
type UserRepository interface {
    Create(id, email, name string) (*user.User, error)
    FindByID(id string) (*user.User, error)
}

type OrderRepository interface {
    Create(orderID, userID string, items []order.OrderItem) (*order.Order, error)
}

// EventPublisher 接口
type EventPublisher interface {
    Publish(event interface{}) error
}
```

#### 1.3 实现 Repository 和 EventPublisher

```go
// infrastructure/repositories.go
package infrastructure

import (
    "fmt"
    "sync"
    "github.com/samber/do/v2"
    "your-project/domain/user"
    "your-project/domain/order"
)

// InMemoryUserRepository 内存实现的 UserRepository
type InMemoryUserRepository struct {
    mu    sync.RWMutex
    users map[string]*user.User
}

func NewInMemoryUserRepository() UserRepository {
    return &InMemoryUserRepository{
        users: make(map[string]*user.User),
    }
}

func (r *InMemoryUserRepository) Create(id, email, name string) (*user.User, error) {
    r.mu.Lock()
    defer r.mu.Unlock()
    
    if _, exists := r.users[id]; exists {
        return nil, fmt.Errorf("user already exists: %s", id)
    }
    
    u := user.NewUser(id, email, name)
    r.users[id] = u
    return u, nil
}

func (r *InMemoryUserRepository) FindByID(id string) (*user.User, error) {
    r.mu.RLock()
    defer r.mu.RUnlock()
    
    u, exists := r.users[id]
    if !exists {
        return nil, fmt.Errorf("user not found: %s", id)
    }
    return u, nil
}

// InMemoryOrderRepository 内存实现的 OrderRepository
type InMemoryOrderRepository struct {
    mu     sync.RWMutex
    orders map[string]*order.Order
}

func NewInMemoryOrderRepository() OrderRepository {
    return &InMemoryOrderRepository{
        orders: make(map[string]*order.Order),
    }
}

func (r *InMemoryOrderRepository) Create(orderID, userID string, items []order.OrderItem) (*order.Order, error) {
    r.mu.Lock()
    defer r.mu.Unlock()
    
    o := &order.Order{
        OrderID: orderID,
        UserID:  userID,
        Items:   items,
        Status:  "created",
    }
    r.orders[orderID] = o
    return o, nil
}

// EventPublisherImpl EventPublisher 实现
type EventPublisherImpl struct {
    pid    *actor.PID
    system *actor.ActorSystem
}

func NewEventPublisher(i do.Injector) (EventPublisher, error) {
    system := do.MustInvoke[*actor.ActorSystem](i)
    root := system.Root
    
    pid := root.Spawn(actor.PropsFromFunc(func(ctx actor.Context) {
        switch msg := ctx.Message().(type) {
        case *user.UserCreatedEvent:
            ctx.Logger().Info("User created event", 
                slog.String("userID", msg.UserID))
        case *user.UserNameUpdatedEvent:
            ctx.Logger().Info("User name updated event",
                slog.String("userID", msg.UserID))
        case *order.OrderCreatedEvent:
            ctx.Logger().Info("Order created event",
                slog.String("orderID", msg.OrderID))
        }
    }))
    
    return &EventPublisherImpl{
        pid:    pid,
        system: system,
    }, nil
}

func (p *EventPublisherImpl) Publish(event interface{}) error {
    p.system.Root.Send(p.pid, event)
    return nil
}
```

#### 1.4 创建 Domain Service Provider 函数

```go
// infrastructure/service_providers.go
package infrastructure

import (
    "github.com/samber/do/v2"
    "github.com/asynkron/protoactor-go/actor"
    "your-project/domain/user"
    "your-project/domain/order"
)

// NewUserServicePID 创建 UserService Actor 的 PID
func NewUserServicePID(i do.Injector) (*actor.PID, error) {
    system := do.MustInvoke[*actor.ActorSystem](i)
    repo := do.MustInvoke[UserRepository](i)
    publisher := do.MustInvoke[EventPublisher](i)
    
    root := system.Root
    pid := root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return user.NewUserServiceWithDI(repo, publisher)
    }))
    
    return pid, nil
}

// NewOrderServicePID 创建 OrderService Actor 的 PID
func NewOrderServicePID(i do.Injector) (*actor.PID, error) {
    system := do.MustInvoke[*actor.ActorSystem](i)
    repo := do.MustInvoke[OrderRepository](i)
    userServicePID := do.MustInvokeNamed[*actor.PID](i, "user-service")
    
    root := system.Root
    pid := root.Spawn(actor.PropsFromProducer(func() actor.Actor {
        return order.NewOrderServiceWithDI(repo, userServicePID)
    }))
    
    return pid, nil
}

// NewServiceRegistry 创建 ServiceRegistry
func NewServiceRegistry(i do.Injector) (*ServiceRegistry, error) {
    userServicePID := do.MustInvokeNamed[*actor.PID](i, "user-service")
    orderServicePID := do.MustInvokeNamed[*actor.PID](i, "order-service")
    
    return &ServiceRegistry{
        UserServicePID:  userServicePID,
        OrderServicePID: orderServicePID,
    }, nil
}
```

#### 1.5 初始化 DI 容器

```go
// infrastructure/do_setup.go
package infrastructure

import (
    "github.com/samber/do/v2"
    "github.com/asynkron/protoactor-go/actor"
)

// InitializeActorSystemWithDo 使用 do 库初始化 ActorSystem
func InitializeActorSystemWithDo() (*Dependencies, error) {
    // 1. 创建 DI 容器
    injector := do.New()
    
    // 2. 注册基础依赖（按依赖顺序注册）
    
    // 注册 ActorSystem（单例）
    do.Provide(injector, func(i do.Injector) (*actor.ActorSystem, error) {
        return actor.NewActorSystem(), nil
    })
    
    // 注册 Repositories
    do.Provide(injector, func(i do.Injector) (UserRepository, error) {
        return NewInMemoryUserRepository(), nil
    })
    
    do.Provide(injector, func(i do.Injector) (OrderRepository, error) {
        return NewInMemoryOrderRepository(), nil
    })
    
    // 注册 EventPublisher（依赖 ActorSystem）
    do.Provide(injector, NewEventPublisher)
    
    // 注册 Domain Service PIDs（命名服务，用于区分）
    do.ProvideNamed(injector, "user-service", NewUserServicePID)
    do.ProvideNamed(injector, "order-service", NewOrderServicePID)
    
    // 注册 ServiceRegistry（依赖其他服务的 PID）
    do.Provide(injector, NewServiceRegistry)
    
    // 3. 获取依赖
    system, err := do.Invoke[*actor.ActorSystem](injector)
    if err != nil {
        return nil, err
    }
    
    registry, err := do.Invoke[*ServiceRegistry](injector)
    if err != nil {
        return nil, err
    }
    
    return &Dependencies{
        Injector:        injector,
        ActorSystem:     system,
        ServiceRegistry: registry,
    }, nil
}
```

#### 1.6 使用 Package 方式组织（推荐）

```go
// infrastructure/do_package.go
package infrastructure

import (
    "github.com/samber/do/v2"
    "github.com/asynkron/protoactor-go/actor"
)

// Package 定义所有服务的 Package
var Package = do.Package(
    // 基础服务
    do.Lazy(func(i do.Injector) (*actor.ActorSystem, error) {
        return actor.NewActorSystem(), nil
    }),
    
    // Repositories
    do.Lazy(func(i do.Injector) (UserRepository, error) {
        return NewInMemoryUserRepository(), nil
    }),
    do.Lazy(func(i do.Injector) (OrderRepository, error) {
        return NewInMemoryOrderRepository(), nil
    }),
    
    // EventPublisher
    do.Lazy(NewEventPublisher),
    
    // Domain Service PIDs（命名服务）
    do.LazyNamed("user-service", NewUserServicePID),
    do.LazyNamed("order-service", NewOrderServicePID),
    
    // ServiceRegistry
    do.Lazy(NewServiceRegistry),
)

// InitializeActorSystemWithDoPackage 使用 Package 方式初始化
func InitializeActorSystemWithDoPackage() (*Dependencies, error) {
    // 使用 Package 创建容器
    injector := do.New(Package)
    
    // 获取依赖
    system := do.MustInvoke[*actor.ActorSystem](injector)
    registry := do.MustInvoke[*ServiceRegistry](injector)
    
    return &Dependencies{
        Injector:        injector,
        ActorSystem:     system,
        ServiceRegistry: registry,
    }, nil
}
```

#### 1.7 在 main.go 中使用

```go
// main.go
package main

import (
    "fmt"
    "time"
    "your-project/infrastructure"
    "your-project/domain/user"
    "your-project/domain/order"
)

func main() {
    // 初始化 DI 容器和 ActorSystem
    deps, err := infrastructure.InitializeActorSystemWithDoPackage()
    if err != nil {
        panic(err)
    }
    defer deps.ActorSystem.Shutdown()
    
    root := deps.ActorSystem.Root
    
    // 使用 Domain Services
    root.Send(deps.ServiceRegistry.UserServicePID, &user.CreateUserCommand{
        UserID: "user-1",
        Email:  "alice@example.com",
        Name:   "Alice",
    })
    
    time.Sleep(100 * time.Millisecond)
    
    // 创建订单
    root.Send(deps.ServiceRegistry.OrderServicePID, &order.CreateOrderCommand{
        OrderID: "order-1",
        UserID:  "user-1",
        Items: []order.OrderItem{
            {ProductID: "prod-1", Quantity: 2, Price: 29.99},
        },
    })
    
    time.Sleep(200 * time.Millisecond)
    
    fmt.Println("Application completed")
}
```

#### 1.8 修改 Domain Service 支持 DI

```go
// domain/user/user_service.go
package user

import (
    "github.com/asynkron/protoactor-go/actor"
    "your-project/infrastructure"
)

type UserService struct {
    repository infrastructure.UserRepository  // 注入 Repository 接口
    publisher  infrastructure.EventPublisher  // 注入 EventPublisher 接口
}

// NewUserServiceWithDI 使用依赖注入创建 UserService
func NewUserServiceWithDI(
    repo infrastructure.UserRepository,
    publisher infrastructure.EventPublisher,
) *UserService {
    return &UserService{
        repository: repo,
        publisher: publisher,
    }
}

func (s *UserService) Receive(ctx actor.Context) {
    switch msg := ctx.Message().(type) {
    case *actor.Started:
        ctx.Logger().Info("UserService started")
        
    case *CreateUserCommand:
        s.handleCreateUser(ctx, msg)
        
    case *GetUserQuery:
        s.handleGetUser(ctx, msg)
        
    case *actor.Stopped:
        ctx.Logger().Info("UserService stopped")
    }
}

func (s *UserService) handleCreateUser(ctx actor.Context, cmd *CreateUserCommand) {
    // 使用注入的 Repository
    user, err := s.repository.Create(cmd.UserID, cmd.Email, cmd.Name)
    if err != nil {
        ctx.Respond(&UserCreatedResponse{
            UserID:  cmd.UserID,
            Success: false,
            Error:   err.Error(),
        })
        return
    }
    
    // 使用注入的 EventPublisher
    s.publisher.Publish(&UserCreatedEvent{
        UserID: user.ID,
        Email:  user.Email,
        Name:   user.Name,
    })
    
    ctx.Respond(&UserCreatedResponse{
        UserID:  user.ID,
        Success: true,
    })
}

func (s *UserService) handleGetUser(ctx actor.Context, query *GetUserQuery) {
    user, err := s.repository.FindByID(query.UserID)
    if err != nil {
        ctx.Respond(&UserResponse{Error: err.Error()})
        return
    }
    
    ctx.Respond(&UserResponse{User: user})
}
```

#### 1.9 samber/do 的优势

- ✅ **类型安全**: 基于泛型，编译时检查
- ✅ **轻量级**: 无外部依赖，只依赖标准库
- ✅ **简单易用**: API 简洁，学习曲线低
- ✅ **性能好**: 无反射，运行时开销小
- ✅ **支持命名服务**: 可以注册多个相同类型的服务
- ✅ **支持 Package**: 可以模块化组织服务

---

### 为什么选择 samber/do？

- ✅ **类型安全**: 基于泛型，编译时检查，避免运行时错误
- ✅ **轻量级**: 无外部依赖，只依赖标准库
- ✅ **性能好**: 无反射，运行时开销小
- ✅ **简单易用**: API 简洁，学习曲线低
- ✅ **支持命名服务**: 可以注册多个相同类型的服务
- ✅ **支持 Package**: 可以模块化组织服务

---

## 总结

Actor 可以很好地配合 DI 使用，推荐使用 **samber/do**：

1. **通过 Producer 函数注入**: 在 `PropsFromProducer` 中创建 Actor 时注入依赖
2. **使用 samber/do**: 类型安全、轻量级、性能好的 DI 库
   - 在 Provider 函数中接收 `do.Injector` 参数
   - 使用 `do.MustInvoke[T]` 获取依赖
   - 使用 `do.ProvideNamed` 注册命名服务
   - 使用 `do.Package` 模块化组织服务

使用 DI 的好处：
- ✅ 更好的可测试性
- ✅ 更清晰的依赖关系
- ✅ 更容易替换实现
- ✅ 符合 SOLID 原则
- ✅ 类型安全（编译时检查）
