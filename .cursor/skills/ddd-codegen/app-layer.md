---
alwaysApply: false
---
# DDD 第六阶段步骤1：用例到应用层设计

## 核心目标

将用例分析结果转换为应用层设计，明确应用服务的组织方式、输入输出、以及领域事件的发布。

## 输出约定

本阶段输出写入 `docs/ddd.md` 第6部分（应用层设计）。输入从同文件第1、2、4、5部分读取。

---

## 参考文档

> 📚 **重要**：输入材料来自 `docs/ddd.md`：
> - 第1部分：业务目标分析
> - 第2部分：用例分析总结
> - 第4部分：目录结构设计
> - 第5部分：概念模型、领域元素提取报告

上述部分提供完整上下文，有助于准确设计应用层。

---

## 一、用例概念

### 1.1 用例的精确定义

用例（Use Case）是从用户角度描述系统行为的一组场景。每个用例描述了用户（或其他系统）与系统之间的一次交互，以达成一个特定的目标。

**用例的四个核心要素**：
- **参与者（Actor）**：谁使用这个功能？
- **目标（Goal）**：用户想要达到什么目的？
- **边界（Boundary）**：在系统内部还是外部？
- **交互（Interaction）**：参与者与系统的交互序列

**用例的特点**：
- 有明确的触发条件：什么情况下开始？
- 有执行步骤：包括基本流程和替代流程
- 有结束状态：成功或失败的结果

### 1.2 用例 vs 业务逻辑

| 维度     | 用例 (Use Case)        | 业务逻辑 (Business Logic)      |
| -------- | ---------------------- | ------------------------------ |
| 视角     | 用户/外部视角          | 系统/内部视角                  |
| 粒度     | 粗粒度（完整用户目标） | 细粒度（具体规则/操作）        |
| 关注点   | 做什么（What）         | 怎么做（How）                  |
| 范围     | 跨多个聚合/组件        | 可能在单个聚合内，也可能跨聚合 |
| 表现形式 | 用户故事、交互场景     | 业务规则、计算逻辑、状态转换   |

**关键区别**：
- **用例**：更偏向于描述"做什么"，是用户视角的功能描述
- **业务逻辑**：更偏向于"怎么做"，是系统内部如何实现这些功能的规则和过程
- **关系**：用例是业务逻辑的组织方式，一个用例会包含多个业务逻辑

### 1.3 用例与业务逻辑的组织

在DDD中：
- **单个聚合内部的业务逻辑**：应该放在聚合根的方法中
- **涉及多个聚合的业务逻辑**：使用领域服务来协调多个聚合完成业务逻辑
- **应用服务**：对应用例，编排领域对象完成用例，不包含业务逻辑

---

## 二、应用服务设计原则

### 2.1 核心原则：两个维度

应用服务设计有两个维度，看似矛盾实则互补：

**维度1：接口设计（用例驱动）**
- 每个接口方法对应一个用例
- 方法名使用业务语言，反映用例意图

**维度2：文件组织（聚合驱动）**
- 相关用例方法组织到同一个文件中
- 文件按聚合根或业务流程命名

### 2.2 应用服务组织方式

**推荐原则**：
- **一个聚合根对应一个应用服务文件**，该文件包含该聚合根相关的所有用例方法
- 例如：`OrderApplicationService` 包含 `placeOrder()`, `cancelOrder()`, `confirmReceipt()` 等方法
- **不是**一个用例一个文件，而是按聚合根或功能模块组织
- 如果某个用例非常复杂，可以单独创建应用服务类，但这是例外情况

**示例**：
```go
// ✅ 正确：一个应用服务文件包含同一聚合根的所有用例方法
type OrderApplicationService interface {
    // 用例1：用户下单
    PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderResult, error)
    
    // 用例2：用户取消订单
    CancelOrder(ctx context.Context, cmd CancelOrderCommand) error
    
    // 用例3：商家确认订单
    ConfirmOrder(ctx context.Context, cmd ConfirmOrderCommand) error
}

// ❌ 错误：每个用例一个单独的应用服务文件
type PlaceOrderService interface { ... }
type CancelOrderService interface { ... }
```

### 2.3 应用服务组织策略

根据系统复杂度选择策略：

**策略1：按聚合组织（推荐的中等复杂度）**
```go
// 📁 application/services/order_application_service.go
type OrderApplicationService interface {
    PlaceOrder(cmd PlaceOrderCommand) (*OrderResult, error)
    CancelOrder(cmd CancelOrderCommand) error
    ConfirmOrder(cmd ConfirmOrderCommand) error
}

// 📁 application/services/payment_application_service.go
type PaymentApplicationService interface {
    InitiatePayment(cmd InitiatePaymentCommand) (*PaymentResult, error)
    RefundPayment(cmd RefundCommand) (*RefundResult, error)
}
```

**策略2：按业务流程组织（复杂系统）**
```go
// 📁 application/services/checkout_application_service.go
type CheckoutApplicationService interface {
    PlaceOrder(cmd PlaceOrderCommand) (*OrderResult, error)
    CalculateOrder(cmd CalculateOrderCommand) (*OrderCalculation, error)
}

// 📁 application/services/fulfillment_application_service.go
type FulfillmentApplicationService interface {
    ConfirmOrder(cmd ConfirmOrderCommand) error
    ShipOrder(cmd ShipOrderCommand) error
}
```

**策略3：命令处理器模式（推荐）**
```go
// 每个用例对应一个命令处理器
type OrderApplicationService struct {
    handlers map[string]CommandHandler
}

func (s *OrderApplicationService) PlaceOrder(cmd PlaceOrderCommand) (*OrderResult, error) {
    handler := s.handlers["PlaceOrder"]
    return handler.Handle(cmd)
}
```

**策略4：CQRS模式（查询分离）**
```go
// 命令侧（写操作）
type OrderCommandService interface {
    PlaceOrder(cmd PlaceOrderCommand) (OrderID, error)
    CancelOrder(cmd CancelOrderCommand) error
}

// 查询侧（读操作）
type OrderQueryService interface {
    GetOrderDetail(query GetOrderQuery) (*OrderDetailDTO, error)
    ListOrders(query ListOrdersQuery) (*OrderListDTO, error)
}
```

### 2.4 应用服务职责

**应用服务负责**：
- ✅ 用例编排：调用领域服务完成用例
- ✅ 事务管理：管理事务边界
- ✅ 参数校验：验证输入参数
- ✅ 错误处理：转换和包装错误
- ✅ 事件发布：发布领域事件

**应用服务不包含**：
- ❌ 业务逻辑：业务逻辑在 Domain 层
- ❌ 技术实现：技术实现在 Infrastructure 层

### 2.5 应用服务设计检查清单

**接口设计（用例维度）**：
- [ ] 每个方法对应一个具体的业务用例
- [ ] 方法名使用业务语言（动词+名词）
- [ ] 输入是命令或查询对象，而不是原始参数
- [ ] 输出是DTO或结果对象，而不是领域对象

**文件组织（聚合维度）**：
- [ ] 相关用例方法组织在同一个文件中
- [ ] 文件按聚合或业务流程命名
- [ ] 单个文件不要过大（建议<500行）
- [ ] 文件职责单一（一个文件一个主要聚合）

**实现原则**：
- [ ] 应用服务只编排，不包含业务逻辑
- [ ] 依赖领域服务处理复杂业务逻辑
- [ ] 通过聚合方法修改领域状态
- [ ] 处理技术异常，不处理业务异常

---

## 三、四步设计法

### 第一步：分析用例输入，定义命令/查询对象

**目的**：明确执行用例需要的所有数据

**动作**：
1. 列出用例所需的所有输入字段
2. 为命令用例创建 `Command` 对象
3. 为查询用例创建 `Query` 对象

**命名规范**：
- 命令对象：`{用例动作}{聚合根}Command`，如 `PlaceOrderCommand`
- 查询对象：`Get{聚合根}{查询类型}Query`，如 `GetOrderDetailQuery`

**示例**：
```go
// 创建订单用例的输入
type PlaceOrderCommand struct {
    UserID          int64                `json:"user_id"`          // 用户ID
    Items           []OrderItemCommand   `json:"items"`            // 商品项列表
    ShippingAddress Address              `json:"shipping_address"` // 配送地址
    PaymentMethod   string               `json:"payment_method"`   // 支付方式
}
```

**检查清单**：
- [ ] 所有必需字段都已列出
- [ ] 字段类型明确（避免使用原始类型，优先使用值对象）
- [ ] 字段有清晰的业务含义说明

---

### 第二步：确定负责的应用服务与方法

**目的**：明确谁来协调用例的执行

**关键决策**：
1. **识别聚合根**：这个用例主要操作哪个核心领域概念？
2. **命名应用服务**：根据聚合根命名，如 `OrderApplicationService`
3. **定义方法**：在服务中为用例定义一个方法，方法名直接反映用例意图

**方法签名规范**：
```go
// 命令用例
func (s *{Aggregate}ApplicationService) {用例动作}(ctx context.Context, cmd {Command}) (*{DTO}, error)

// 查询用例
func (s *{Aggregate}QueryService) {查询动作}(ctx context.Context, query {Query}) (*{DTO}, error)
```

**示例**：
```go
// OrderApplicationService 订单应用服务接口
type OrderApplicationService interface {
    // PlaceOrder 创建订单用例
    PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderDTO, error)
    
    // CancelOrder 取消订单用例
    CancelOrder(ctx context.Context, cmd CancelOrderCommand) (*OrderCancelledDTO, error)
}

// OrderQueryService 订单查询服务接口
type OrderQueryService interface {
    // GetOrderDetail 查询订单详情用例
    GetOrderDetail(ctx context.Context, query GetOrderQuery) (*OrderDetailDTO, error)
}
```

**组织原则**：
- ✅ **正确**：一个应用服务文件包含同一聚合根的所有用例方法
- ❌ **错误**：每个用例一个单独的应用服务文件

**检查清单**：
- [ ] 应用服务名称反映聚合根（如 `OrderApplicationService`）
- [ ] 方法名使用业务语言（如 `placeOrder` 而非 `saveOrder`）
- [ ] 相关用例已组织在同一服务中

---

### 第三步：分析用例输出，定义返回DTO

**目的**：明确调用方成功执行后能得到什么

**动作**：
1. 列出需要返回给前端或调用方的所有数据
2. 创建数据传输对象（DTO）
3. DTO 只包含展示所需的数据，不包含业务逻辑

**命名规范**：
- DTO：`{聚合根}DTO` 或 `{用例动作}{聚合根}DTO`，如 `OrderDTO`, `OrderDetailDTO`

**示例**：
```go
type OrderDTO struct {
    OrderID     int64          `json:"order_id"`     // 订单ID
    TotalAmount decimal.Decimal `json:"total_amount"` // 订单总金额
    Status      string         `json:"status"`        // 订单状态
    CreateTime  time.Time      `json:"create_time"`  // 创建时间
    Items       []OrderItemDTO `json:"items"`        // 订单项详情
}
```

**设计原则**：
- DTO 是面向展示的，可能组合多个领域对象的信息
- DTO 使用 JSON 标签支持序列化
- DTO 只包含数据，不包含业务逻辑

**检查清单**：
- [ ] DTO 包含所有必要的返回字段
- [ ] DTO 不包含业务逻辑
- [ ] DTO 字段类型明确

---

### 第四步：分析后续影响，定义领域事件

**目的**：明确用例执行后，需要通知系统其他部分做什么

**动作**：
1. 问："这个用例完成后，系统里还有哪些关联业务需要被触发？"
2. 识别需要发布领域事件的场景
3. 定义领域事件及其携带数据

**事件命名规范**：
- 使用过去时态：`{聚合根}{动作}Event`，如 `OrderPlacedEvent`, `OrderCancelledEvent`

**示例**：
```go
type OrderPlacedEvent struct {
    OrderID     int64          `json:"order_id"`     // 订单ID
    UserID      int64          `json:"user_id"`      // 用户ID
    Items       []OrderItem    `json:"items"`        // 订单项（供库存系统扣减）
    TotalAmount decimal.Decimal `json:"total_amount"` // 订单总金额
    CreatedAt   time.Time      `json:"created_at"`   // 创建时间
}
```

**事件发布时机**：
- 在用例成功完成后发布
- 事件应该包含足够的信息，以便其他上下文处理

**检查清单**：
- [ ] 事件名称使用过去时态
- [ ] 事件包含足够的信息供订阅者处理
- [ ] 事件在用例成功完成后发布

---

## 四、设计矩阵

将四步分析结果汇总成设计矩阵：

| 用例名称     | 命令/查询对象      | 应用服务与方法                        | 返回DTO           | 领域事件            |
| ------------ | ------------------ | ------------------------------------- | ----------------- | ------------------- |
| 创建订单     | PlaceOrderCommand  | OrderApplicationService.placeOrder()  | OrderDTO          | OrderPlacedEvent    |
| 取消订单     | CancelOrderCommand | OrderApplicationService.cancelOrder() | OrderCancelledDTO | OrderCancelledEvent |
| 查询订单详情 | GetOrderQuery      | OrderQueryService.getOrderDetail()    | OrderDetailDTO    | (无)                |

---

## 五、目录结构

应用层的标准目录结构：

```
internal/modules/{context}/
├── application/
│   ├── services/                    # 应用服务目录
│   │   ├── {aggregate}_application_service.go      # 命令服务（按聚合根组织）
│   │   └── {aggregate}_query_service.go           # 查询服务（可选，可分离）
│   ├── dtos/                        # 返回的DTO目录
│   │   ├── {aggregate}_dto.go
│   │   └── {action}_{aggregate}_dto.go
│   ├── commands/                    # 命令对象目录
│   │   └── {action}_{aggregate}_command.go
│   ├── queries/                     # 查询对象目录
│   │   └── get_{aggregate}_{type}_query.go
│   └── eventhandlers/              # 事件处理器目录
│       └── {event}_handler.go
└── domain/
    └── events/
        └── {event}.go
```

**说明**：
- `services/`：应用服务接口和实现
- `dtos/`：数据传输对象
- `commands/`：命令对象（用于命令用例）
- `queries/`：查询对象（用于查询用例）
- `eventhandlers/`：事件处理器（监听领域事件）

**Go 命名约定**：
- 文件名使用下划线命名（snake_case）：`order_application_service.go`
- 类型名使用驼峰命名（PascalCase）：`OrderApplicationService`
- 字段名使用驼峰命名（PascalCase），JSON 标签使用下划线：`OrderID int64 \`json:"order_id"\``

---

## 六、质量检查清单

### ✅ 完整性检查
- [ ] 用例的每项输入都有对应的 Command/Query 对象
- [ ] 用例的每项输出都有对应的 DTO
- [ ] 用例的后续影响都有对应的领域事件（如适用）

### ✅ 单一职责检查
- [ ] Command/Query 对象只承载数据，不包含业务逻辑
- [ ] 应用服务方法只描述协调步骤（调用领域服务、保存到仓库、发布事件）
- [ ] DTO 只用于展示，不包含业务逻辑

### ✅ 命名一致性检查
- [ ] 全部使用业务语言（如 `placeOrder`）而非技术语言（如 `saveOrder`）
- [ ] 命名遵循规范（Command、DTO、Event 的命名规范）
- [ ] 应用服务名称反映聚合根

### ✅ 组织合理性检查
- [ ] 相关用例按聚合根组织在同一应用服务文件中
- [ ] 命令用例和查询用例可以分离（如 `OrderApplicationService` 和 `OrderQueryService`）
- [ ] 目录结构清晰，符合标准结构

---

## 七、设计示例

### 示例：创建订单用例

#### 第一步：输入分析
```go
// PlaceOrderCommand 创建订单命令
type PlaceOrderCommand struct {
    UserID          int64              `json:"user_id" validate:"required"`
    Items           []OrderItemCommand `json:"items" validate:"required,min=1"`
    ShippingAddress Address            `json:"shipping_address" validate:"required"`
    PaymentMethod   string             `json:"payment_method" validate:"required"`
}
```

#### 第二步：应用服务与方法
```go
// OrderApplicationService 订单应用服务接口
type OrderApplicationService interface {
    // PlaceOrder 创建订单
    PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderDTO, error)
}

// orderApplicationService 订单应用服务实现
type orderApplicationService struct {
    orderRepo    domain.OrderRepository
    eventBus     domain.EventBus
    // ... 其他依赖
}

// PlaceOrder 实现创建订单用例
func (s *orderApplicationService) PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderDTO, error) {
    // 1. 调用领域服务创建订单
    // 2. 保存到仓库
    // 3. 发布领域事件
    // 4. 返回DTO
}
```

#### 第三步：输出DTO
```go
// OrderDTO 订单数据传输对象
type OrderDTO struct {
    OrderID     int64          `json:"order_id"`
    TotalAmount decimal.Decimal `json:"total_amount"`
    Status      string         `json:"status"`
    CreateTime  time.Time      `json:"create_time"`
    Items       []OrderItemDTO `json:"items"`
}
```

#### 第四步：领域事件
```go
// OrderPlacedEvent 订单已创建事件
type OrderPlacedEvent struct {
    OrderID     int64          `json:"order_id"`
    UserID      int64          `json:"user_id"`
    Items       []OrderItem    `json:"items"`
    TotalAmount decimal.Decimal `json:"total_amount"`
    CreatedAt  time.Time        `json:"created_at"`
}

// EventType 返回事件类型
func (e OrderPlacedEvent) EventType() string {
    return "order.placed"
}
```

---

## 八、注意事项

1. **应用服务不包含业务逻辑**：应用服务只负责协调，业务逻辑在领域层
2. **DTO 与领域对象分离**：DTO 是面向展示的，不要直接暴露领域对象
3. **事件发布时机**：在用例成功完成后发布，确保数据一致性
4. **命令与查询分离**：可以创建独立的查询服务（CQRS 模式）
5. **错误处理**：在应用服务中处理错误，返回 `error` 类型，使用 Go 的错误处理模式
6. **Context 传递**：所有方法第一个参数使用 `context.Context`，支持超时和取消
7. **接口与实现分离**：定义接口类型，实现结构体，便于测试和依赖注入
8. **JSON 标签**：DTO 和 Command/Query 对象使用 JSON 标签，支持序列化
9. **验证标签**：可以使用 `validate` 标签进行输入验证（如使用 `github.com/go-playground/validator`）

---

## 九、输出文档

完成设计后，应写入 `docs/ddd.md` 第6部分（应用层设计）：

1. **设计矩阵**：用例与设计构件的映射表
2. **应用服务接口定义**：所有应用服务的接口签名（Go interface）
3. **DTO 定义清单**：所有 DTO 的字段定义（Go struct with JSON tags）
4. **Command/Query 定义清单**：所有命令和查询对象的字段定义
5. **领域事件清单**：所有领域事件及其携带数据（Go struct）
6. **目录结构说明**：应用层的目录组织方式（Go 项目结构）
7. **应用层设计文档**：完整的应用层设计内容
8. **优化方案**：应用层优化方案

> 📝 **重要**：以上内容均写入 `docs/ddd.md` 第6部分，不单独成文件。

---

## 十、Go 特定最佳实践

### 1. 接口设计
```go
// 接口定义在应用层
type OrderApplicationService interface {
    PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderDTO, error)
}

// 实现结构体（小写开头，包内可见）
type orderApplicationService struct {
    orderRepo domain.OrderRepository
    eventBus  domain.EventBus
}
```

### 2. 错误处理
```go
// 使用 Go 标准错误处理
func (s *orderApplicationService) PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderDTO, error) {
    // 验证输入
    if err := validateCommand(cmd); err != nil {
        return nil, fmt.Errorf("invalid command: %w", err)
    }
    
    // 业务逻辑...
    
    // 返回错误或结果
    return dto, nil
}
```

### 3. Context 使用
```go
// 所有方法第一个参数使用 context.Context
func (s *orderApplicationService) PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderDTO, error) {
    // 检查上下文是否已取消
    select {
    case <-ctx.Done():
        return nil, ctx.Err()
    default:
    }
    
    // 使用上下文传递超时、取消等控制信息
}
```

### 4. 依赖注入
```go
// 构造函数注入依赖
func NewOrderApplicationService(
    orderRepo domain.OrderRepository,
    eventBus domain.EventBus,
) OrderApplicationService {
    return &orderApplicationService{
        orderRepo: orderRepo,
        eventBus:  eventBus,
    }
}
```

---

**参考输入**：`docs/ddd.md` 第1、2、4、5部分。

**输出成果**：写入 `docs/ddd.md` 第6部分（应用层设计），包括
- 应用层设计文档
- 应用服务接口定义（Go interface）
- DTO 和 Command/Query 对象定义（Go struct）
- 领域事件定义（Go struct）
