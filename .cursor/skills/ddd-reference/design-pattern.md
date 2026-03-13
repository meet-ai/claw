---
alwaysApply: false
---
# DDD 命令模式：关键逻辑

## 定位与分层（必记）

- **命令模式只在应用层**：Command = 用例输入 DTO，应用服务 = 命令处理器，编排领域对象。
- **领域层禁止**：不定义 Command 接口、实体不持有 Command、领域方法只接受领域对象参数。

| 层 | 职责 |
|----|------|
| 接口层 | 请求 → Command → Dispatch |
| 应用层 | 取聚合 → 调领域方法 → 持久化 → 发事件/通知 |
| 领域层 | 实体方法(Confirm/Cancel)、领域服务、领域事件，不感知命令 |

## 拆分大方法时的形态

- 每步 → 一个 Command（Execute + 可选 Rollback）。
- CommandExecutor：顺序执行，失败则逆序 Rollback。
- 命令间数据：前一命令出口字段（如 `fetchCmd.Order`）或 CommandContext。

## 检查清单

- [ ] 领域层无 Command 类型
- [ ] 应用服务方法如 `ProcessXxx(ctx, cmd XxxCommand)`
- [ ] 控制器只做「请求→Command→Dispatch」
- [ ] 命令仅数据，无业务逻辑

---

# 一、问题：臃肿大方法

单方法多步骤（验证→取数据→业务校验→调外部→持久化→通知）导致难维护、难测、难复用、事务与回滚混乱。

**解法**：每步拆成独立 Command，由 Executor 顺序执行 + 失败逆序回滚。

---

# 二、命令接口与执行器

```go
type Command interface {
    Execute(ctx context.Context) error
    Rollback(ctx context.Context) error
    Name() string
}

type CommandExecutor struct {
    commands []Command
    executed []Command
}

func (e *CommandExecutor) Execute(ctx context.Context) error {
    for _, cmd := range e.commands {
        if err := cmd.Execute(ctx); err != nil {
            e.rollback(ctx) // 逆序回滚已执行的
            return err
        }
        e.executed = append(e.executed, cmd)
    }
    return nil
}
```

命令示例：步骤带出口字段供后续命令使用。

```go
type FetchOrderCommand struct {
    orderID string
    repo    OrderRepository
    Order   *domain.Order  // 出口，给后续命令用
}

func (c *FetchOrderCommand) Execute(ctx context.Context) error {
    order, err := c.repo.FindByID(ctx, c.orderID)
    if err != nil { return err }
    c.Order = order
    return nil
}
```

组合使用（应用层编排）：

```go
func (s *OrderService) ProcessOrder(ctx context.Context, orderID string) error {
    exec := commands.NewCommandExecutor()
    exec.AddCommand(commands.NewValidateOrderCommand(orderID, s.orderRepo))
    fetchCmd := commands.NewFetchOrderCommand(orderID, s.orderRepo)
    exec.AddCommand(fetchCmd)
    exec.AddCommand(commands.NewValidateBusinessRulesCommand(fetchCmd.Order))
    // ... 其他命令，用 fetchCmd.Order 等传递数据
    return exec.Execute(ctx)
}
```

---

# 三、DDD 分层：命令在应用层

**领域层**：只做业务，不出现 Command。

```go
// ❌ 领域层不要
type Command interface { Execute(ctx context.Context) error }
type Order struct { commands []Command }

// ✅ 领域层
type Order struct { ID OrderID; Status OrderStatus; Items []OrderItem }
func (o *Order) Confirm() error { /* 业务规则 */ return nil }
func (o *Order) Cancel(reason string) error { /* 业务规则 */ return nil }
```

**应用层**：命令 DTO + 应用服务处理命令。

```go
// 命令 = 用例输入（仅数据）
type ProcessOrderCommand struct { OrderID, PaymentID, Operator string }

// 应用服务：编排领域对象
func (s *OrderApplicationService) ProcessOrder(ctx context.Context, cmd ProcessOrderCommand) error {
    order, _ := s.orderRepo.FindByID(ctx, domain.OrderID(cmd.OrderID))
    if err := order.Confirm(); err != nil { return err }
    // 支付、持久化、发事件、通知...
    return s.orderRepo.Save(ctx, order)
}
```

**接口层**：请求转 Command，再 Dispatch。

```go
func (c *OrderController) ProcessOrder(w http.ResponseWriter, r *http.Request) {
    var req ProcessOrderRequest
    json.NewDecoder(r.Body).Decode(&req)
    cmd := &commands.ProcessOrderCommand{OrderID: req.OrderID, PaymentID: req.PaymentID, Operator: getCurrentUser(r)}
    if _, err := c.commandBus.Dispatch(r.Context(), cmd); err != nil { /* ... */ }
}
```

可选：CommandBus 按命令类型分发到对应 Handler（Handler 内调应用服务）。

---

# 四、易错点

1. **领域层出现 Command**：领域模型只应有业务方法(Confirm/Cancel)，不应 `Execute(cmd Command)`。
2. **命令里写业务逻辑**：Command 只做 DTO，业务判断在领域方法或应用服务里。
3. **回滚顺序**：Executor 回滚必须按执行顺序的**逆序**，且回滚失败要继续回滚其余。

---

# 五、简化实现（Go）

无回滚需求时可用函数链：

```go
type CommandFunc func(ctx context.Context) error
type Chain struct { fns []CommandFunc }
func (c *Chain) Add(f CommandFunc) { c.fns = append(c.fns, f) }
func (c *Chain) Execute(ctx context.Context) error {
    for _, fn := range c.fns { if err := fn(ctx); err != nil { return err } }
    return nil
}
```

---

# 六、适用场景

- 应用层：复杂用例、多聚合/外部调用编排。
- 接口层：请求 → 命令。
- 工作流/管道：步骤即 Command，Executor 统一执行与回滚。
- CQRS 写端：写操作以命令形式入队或同步执行。
