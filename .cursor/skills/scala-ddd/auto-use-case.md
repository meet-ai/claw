---
alwaysApply: false
---

# 阶段2：用例实现设计（逐个用例深入）

**参考文档**：本文档是 `@.cursor/rules/ddd-auto-coding.mdc` 的阶段2详细说明

**目标**：为每个用例设计详细的实现方案

**关键决策点**：
- ⭐ **决策点2.1**：确定Application Service数量和接口（在深入设计前汇总）
- ⭐ **决策点2.2**：确定Ports对外服务接口（每个上下文的对外接口）
- ⭐ **决策点2.3**：确定Domain Service接口（跨聚合逻辑和复杂业务规则）

**工作方式**：
1. **先汇总**：汇总所有用例，确定Application Service组织方式
2. **再深入**：选择一个用例深入设计
3. **设计接口**：设计应用层接口（Command/Query/DTO）
4. **识别领域服务**：使用四步分析法识别和定义领域服务接口（关键决策点2.3）
5. **设计逻辑**：设计领域层逻辑（聚合、领域服务）
6. **设计流程**：设计实现流程（调用链）
7. **设计Ports**：设计对外服务接口（Ports）

**文档追踪**：
- `docs/ddd/4-战术设计/[context-name]/02-application-services.md`（新增：应用服务汇总）
- `docs/ddd/4-战术设计/[context-name]/03-commands.md`
- `docs/ddd/4-战术设计/[context-name]/04-aggregates.md`
- `docs/ddd/4-战术设计/[context-name]/06-domain-services.md`
- `docs/ddd/4-战术设计/[context-name]/09-ports-interfaces.md`（新增：Ports接口）
- `docs/ddd/5-实现准备/sub-processes/[context]-process.yaml`

---

## 2.1 应用服务汇总设计（关键决策点2.1：确定Application Service数量和接口）

**目标**：汇总所有用例，确定Application Service的组织方式和数量

**参考文档**：`@.cursor/rules/ddd-6-1-usecase-2-applayer.mdc`, `@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`

**工作方式**：按聚合根组织应用服务，一个聚合根对应一个应用服务文件

### 2.1.1 应用服务组织原则

**核心原则**：**一个聚合根对应一个应用服务文件**

**组织方式对比**：

| 组织方式                 | 文件结构                                                | 优点                       | 缺点                         | 推荐度   |
| ------------------------ | ------------------------------------------------------- | -------------------------- | ---------------------------- | -------- |
| **按聚合根组织**（推荐） | `order_application_service.go` 包含所有Order用例        | 高内聚、依赖集中、易于维护 | -                            | ✅ 推荐   |
| 按用例组织               | `create_order_service.go`, `cancel_order_service.go` 等 | 职责单一                   | 文件过多、依赖重复、难以维护 | ❌ 不推荐 |

**为什么按聚合根组织**：

1. **高内聚**：所有围绕同一聚合的用例组织在一起，便于理解和维护
2. **依赖集中**：所有用例共享相同的仓储和领域服务依赖，只需注入一次
3. **易于维护**：修改一个聚合的逻辑只需修改一个文件
4. **职责清晰**：每个应用服务文件只关注一个聚合根的生命周期

**设计原则**：
- 聚合根 = 业务概念的一致性边界
- 围绕该聚合的所有用例应该组织在一起
- 应用服务文件按聚合根组织

text
你：在深入设计每个用例之前，先汇总所有用例，确定需要几个Application Service。

**应用服务组织原则**（参考 `@.cursor/rules/ddd-6-1-usecase-2-applayer.mdc`）：
- **一个聚合根对应一个应用服务文件**
- 该文件包含该聚合根相关的所有用例方法
- 例如：`OrderApplicationService` 包含 `PlaceOrder()`, `CancelOrder()`, `ConfirmReceipt()` 等方法
- **不是**一个用例一个文件，而是按聚合根或功能模块组织

**为什么按聚合根组织**：
1. **高内聚**：所有Order相关用例在一个文件中，便于理解和维护
2. **依赖集中**：所有用例共享相同的仓储（OrderRepository）和领域服务依赖，只需注入一次
3. **易于维护**：修改Order相关逻辑只需修改一个文件
4. **职责清晰**：每个应用服务文件只关注一个聚合根的生命周期

### 2.1.2 应用服务汇总表

text
你：现在汇总所有用例，确定应用服务组织方式。

**应用服务汇总表**：

| 聚合根    | 应用服务名称                | 包含的用例方法                          | 文件位置                                                | 主要依赖（仓储）    | 主要依赖（领域服务）                 |
| --------- | --------------------------- | --------------------------------------- | ------------------------------------------------------- | ------------------- | ------------------------------------ |
| Order     | OrderApplicationService     | PlaceOrder, CancelOrder, ConfirmReceipt | `application/services/order_application_service.go`     | OrderRepository     | PricingService, InventoryCoordinator |
| Order     | OrderQueryService           | GetOrderDetail, ListOrders              | `application/services/order_query_service.go`           | OrderRepository     | -                                    |
| Inventory | InventoryApplicationService | ReserveInventory, ReleaseInventory      | `application/services/inventory_application_service.go` | InventoryRepository | -                                    |
| Cart      | CartApplicationService      | AddToCart, RemoveFromCart, ClearCart    | `application/services/cart_application_service.go`      | CartRepository      | -                                    |

**应用服务职责说明**：

| 应用服务名称                    | 职责范围                            | 协调的领域对象                                  |
| ------------------------------- | ----------------------------------- | ----------------------------------------------- |
| **OrderApplicationService**     | Order聚合的所有命令用例（改变状态） | Order聚合、PricingService、InventoryCoordinator |
| **OrderQueryService**           | Order聚合的所有查询用例（读取状态） | OrderRepository（只读）                         |
| **InventoryApplicationService** | Inventory聚合的所有用例             | Inventory聚合                                   |
| **CartApplicationService**      | Cart聚合的所有用例                  | Cart聚合                                        |

**关键产出**：
- ✅ **Application Service数量**：确定了4个应用服务
- ✅ **每个应用服务的接口方法**：已明确（方法签名待详细设计）
- ✅ **应用服务文件位置**：已明确
- ✅ **应用服务依赖关系**：已明确（每个服务依赖的仓储和领域服务）

**文档更新**：`docs/ddd/4-战术设计/[context-name]/02-application-services.md`

**需要您确认**：
1. 应用服务的组织方式是否合理？（一个聚合根一个服务文件）
2. 用例方法是否都分配到了正确的应用服务？
3. 是否有遗漏的应用服务？
4. 应用服务的依赖关系是否合理？

请确认或提出修改建议。

### 2.1.3 应用服务与领域服务的区别

**核心区别对比表**：

| 维度         | 应用服务 (Application Service)     | 领域服务 (Domain Service)          |
| ------------ | ---------------------------------- | ---------------------------------- |
| **所在层**   | 应用层 (Application Layer)         | 领域层 (Domain Layer)              |
| **职责**     | 协调用例执行流程，不包含业务逻辑   | 封装跨聚合的业务逻辑               |
| **组织原则** | 按聚合根组织文件                   | 按业务能力组织文件                 |
| **何时使用** | 需要编排多个领域对象完成用例       | 业务逻辑涉及多个聚合               |
| **状态**     | 无状态（Stateless）                | 无状态（Stateless）                |
| **输入输出** | DTO/Command → DTO/Response         | 领域对象 → 领域对象                |
| **事务管理** | 是（通常一个用例一个事务）         | 否（由应用层管理）                 |
| **依赖**     | 领域服务、仓储接口、外部服务适配器 | 领域模型（实体、值对象、仓储接口） |
| **调用者**   | 用户界面、API控制器、其他应用服务  | 应用层服务、其他领域服务           |
| **示例**     | `OrderAppService.PlaceOrder()`     | `PricingService.CalculateTotal()`  |

**职责边界说明**：

text
你：现在明确应用服务和领域服务的职责边界。

**应用服务职责**（✅ 应该做）：
1. **用例编排**：协调多个领域对象完成用例流程
2. **事务管理**：管理事务边界（一个用例一个事务）
3. **输入验证**：验证输入参数（技术层面，非业务规则）
4. **错误处理**：转换和包装错误，返回给调用方
5. **调用领域服务**：调用领域服务执行业务逻辑
6. **调用聚合方法**：调用聚合根方法修改聚合状态
7. **调用仓储**：保存和查询聚合
8. **发布领域事件**：在用例完成后发布领域事件

**应用服务职责**（❌ 不应该做）：
1. **包含业务逻辑**：业务逻辑应该在领域层（聚合或领域服务）
2. **包含技术实现**：技术实现在基础设施层
3. **直接操作数据库**：通过仓储接口操作
4. **直接调用外部API**：通过适配器调用

**领域服务职责**（✅ 应该做）：
1. **封装跨聚合业务逻辑**：涉及多个聚合的复杂业务规则
2. **协调多个聚合**：协调多个聚合完成业务操作
3. **外部系统交互**：与外部系统交互的业务逻辑（通过接口隔离）

**领域服务职责**（❌ 不应该做）：
1. **管理事务**：事务管理由应用层负责
2. **包含用例编排逻辑**：用例编排是应用层的职责
3. **直接操作数据库**：通过仓储接口操作

**协作模式示例**：

```go
// 应用服务：协调用例流程（不包含业务逻辑）
func (s *OrderApplicationService) PlaceOrder(cmd PlaceOrderCommand) (*OrderResult, error) {
    // 1. 输入验证（技术层面）
    if err := validateCommand(cmd); err != nil {
        return nil, err
    }
    
    // 2. 调用领域服务：检查库存（业务逻辑在领域服务）
    stockOk, err := s.inventoryCoordinator.CheckStockAvailability(cmd.Items)
    if err != nil {
        return nil, err
    }
    
    // 3. 调用领域服务：计算价格（业务逻辑在领域服务）
    total, err := s.pricingService.CalculateOrderTotal(cmd.Items, cmd.CustomerID, cmd.CouponCode)
    if err != nil {
        return nil, err
    }
    
    // 4. 创建聚合（调用工厂方法）
    order, err := domain.NewOrder(cmd.CustomerID, cmd.Items, total)
    if err != nil {
        return nil, err
    }
    
    // 5. 保存聚合
    if err := s.orderRepo.Save(order); err != nil {
        return nil, err
    }
    
    // 6. 发布领域事件
    s.eventPublisher.Publish(domain.NewOrderCreatedEvent(order.ID()))
    
    // 7. 返回DTO
    return &OrderResult{OrderID: order.ID(), Total: total}, nil
}
```

**需要您确认**：
1. 应用服务和领域服务的职责边界是否清晰？
2. 是否有职责混淆的情况需要调整？

请确认或提出修改建议。

---

## 2.2 选择用例深入设计

text
你：现在我们需要逐个用例深入设计。让我们从核心用例开始。

**建议的优先级**：
1. **CheckoutCart**（结算购物车）- 核心业务流程
2. **CreateOrder**（创建订单）- 基础功能
3. **ReserveInventory**（预留库存）- 关键业务规则

**您想先设计哪个用例？**

如果选择 CheckoutCart，我将：
1. 设计应用层接口（CheckoutCommand, CheckoutResult）
2. 识别领域服务接口（使用四步分析法，阶段2.4）
3. 设计领域层逻辑（Order聚合、领域服务）
4. 设计实现流程（完整的调用链）
5. 创建 Mock 实现验证

请告诉我您的选择。

---

## 2.3 应用层接口详细设计

**目标**：为每个应用服务设计详细的接口方法签名

**参考文档**：`@.cursor/rules/ddd-6-1-usecase-2-applayer.mdc`, `@.cursor/rules/ddd-100-app-service.mdc`

**工作方式**：基于用例分析和应用服务汇总，设计每个应用服务的详细接口

### 2.3.1 应用服务接口设计原则

**核心设计原则**：

| 原则                     | 说明                                           | 示例                                 |
| ------------------------ | ---------------------------------------------- | ------------------------------------ |
| **一个用例对应一个方法** | 每个用例对应一个应用服务方法                   | `PlaceOrder()` 对应创建订单用例      |
| **使用命令对象作为输入** | 命令用例使用Command对象，查询用例使用Query对象 | `PlaceOrderCommand`, `GetOrderQuery` |
| **返回DTO或领域事件**    | 返回数据传输对象，不直接返回领域对象           | `OrderDTO`, `OrderResult`            |
| **异常通过返回值**       | 使用Go的error返回值，不panic                   | `(*OrderResult, error)`              |
| **不包含业务逻辑**       | 只负责编排，业务逻辑在领域层                   | 调用领域服务，不实现业务规则         |

**应用服务 vs 领域服务接口对比**：

| 对比项       | 应用服务接口             | 领域服务接口               |
| ------------ | ------------------------ | -------------------------- |
| **输入类型** | Command/Query对象（DTO） | 领域对象（实体、值对象）   |
| **输出类型** | DTO/Response             | 领域对象（值对象）         |
| **方法命名** | 用例动作（PlaceOrder）   | 业务能力（CalculateTotal） |
| **职责**     | 协调用例流程             | 封装业务逻辑               |

text
你：基于用例分析和应用服务汇总，现在设计每个应用服务的详细接口。

**设计原则**：
- 一个用例对应一个应用服务方法
- 使用命令对象（Command）作为输入
- 返回DTO或领域事件
- 异常通过返回值而非panic
- **不包含业务逻辑**：只负责编排，业务逻辑在领域层

### 2.3.2 应用服务接口设计示例

**接口设计示例**：

```go
// ============ 应用服务接口定义 ============
// 📁 application/services/order_application_service.go

// OrderApplicationService 订单应用服务接口
// 职责：协调Order聚合的所有用例，不包含业务逻辑
type OrderApplicationService interface {
    // PlaceOrder 创建订单用例
    // 输入：PlaceOrderCommand - 包含用户ID、商品列表、送货地址等
    // 输出：OrderResult - 包含订单ID、总金额、预计送达时间
    // 职责：协调流程（调用领域服务、创建聚合、保存、发布事件）
    // 异常：返回错误而非panic
    PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderResult, error)
    
    // CancelOrder 取消订单用例
    // 输入：CancelOrderCommand - 包含订单ID、取消原因
    // 输出：OrderCancelledResult - 包含取消结果
    // 职责：协调流程（获取订单、调用聚合方法、保存、发布事件）
    CancelOrder(ctx context.Context, cmd CancelOrderCommand) (*OrderCancelledResult, error)
    
    // ConfirmReceipt 确认收货用例
    // 输入：ConfirmReceiptCommand - 包含订单ID
    // 输出：OrderConfirmedResult - 包含确认结果
    // 职责：协调流程（获取订单、调用聚合方法、保存、发布事件）
    ConfirmReceipt(ctx context.Context, cmd ConfirmReceiptCommand) (*OrderConfirmedResult, error)
}

// ============ 命令对象定义 ============
// 📁 application/commands/place_order_command.go

// PlaceOrderCommand 创建订单命令
// 特点：只包含数据，无业务逻辑
type PlaceOrderCommand struct {
    UserID          string         `json:"user_id" validate:"required"`
    CartID          string         `json:"cart_id" validate:"required"`
    PaymentMethod   PaymentMethod  `json:"payment_method" validate:"required"`
    ShippingAddress Address        `json:"shipping_address" validate:"required"`
    CouponCode      *string        `json:"coupon_code,omitempty"` // 可选
}

// ============ DTO定义 ============
// 📁 application/dtos/order_result.go

// OrderResult 订单结果DTO
// 特点：只包含展示数据，无业务逻辑
type OrderResult struct {
    OrderID           string    `json:"order_id"`
    TotalAmount       Money     `json:"total_amount"`
    EstimatedDelivery time.Time `json:"estimated_delivery"`
    NextSteps         []string  `json:"next_steps"` // 下一步提示
}
```

**应用服务实现示例**（展示职责边界）：

```go
// ============ 应用服务实现 ============
// 📁 application/services/order_application_service_impl.go

type orderApplicationServiceImpl struct {
    // 依赖：当前聚合的仓储
    orderRepo domain.OrderRepository
    
    // 依赖：领域服务（跨聚合业务逻辑）
    pricingService   domain.PricingService
    inventoryService domain.InventoryCoordinator
    paymentService   domain.PaymentProcessor
    
    // 依赖：其他聚合的仓储（只读）
    cartRepo     domain.CartRepository
    customerRepo domain.CustomerRepository
    
    // 依赖：基础设施服务
    eventPublisher EventPublisher
    logger         Logger
}

func (s *orderApplicationServiceImpl) PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderResult, error) {
    // ✅ 应用服务职责：用例编排（不包含业务逻辑）
    
    // 1. 输入验证（技术层面）
    if err := validateCommand(cmd); err != nil {
        return nil, fmt.Errorf("输入验证失败: %w", err)
    }
    
    // 2. 获取购物车（调用仓储）
    cart, err := s.cartRepo.FindByID(ctx, cmd.CartID)
    if err != nil {
        return nil, fmt.Errorf("获取购物车失败: %w", err)
    }
    
    // 3. 调用领域服务：检查库存（业务逻辑在领域服务）
    stockOk, err := s.inventoryService.CheckStockAvailability(ctx, cart.Items)
    if err != nil {
        return nil, fmt.Errorf("库存检查失败: %w", err)
    }
    if !stockOk {
        return nil, errors.New("库存不足")
    }
    
    // 4. 调用领域服务：计算价格（业务逻辑在领域服务）
    total, err := s.pricingService.CalculateOrderTotal(
        ctx,
        cart.Items,
        cmd.UserID,
        cmd.CouponCode,
    )
    if err != nil {
        return nil, fmt.Errorf("价格计算失败: %w", err)
    }
    
    // 5. 创建聚合（调用工厂方法，业务逻辑在聚合内部）
    // 工厂方法封装了创建逻辑和业务规则验证
    order, err := domain.NewOrder(cmd.UserID, cart.Items, total, cmd.ShippingAddress)
    if err != nil {
        return nil, fmt.Errorf("创建订单失败: %w", err)
    }
    
    // 注意：聚合创建后，可以通过聚合根方法修改状态
    // 例如：order.AddItem(), order.ConfirmPayment() 等
    
    // 6. 保存聚合（调用仓储）
    if err := s.orderRepo.Save(ctx, order); err != nil {
        return nil, fmt.Errorf("保存订单失败: %w", err)
    }
    
    // 7. 调用领域服务：预留库存（业务逻辑在领域服务）
    reservationID, err := s.inventoryService.ReserveStockForOrder(ctx, order.ID(), cart.Items)
    if err != nil {
        // 补偿：删除订单
        s.orderRepo.Delete(ctx, order.ID())
        return nil, fmt.Errorf("库存预留失败: %w", err)
    }
    
    // 8. 发布领域事件
    s.eventPublisher.Publish(domain.NewOrderCreatedEvent(order.ID()))
    
    // 9. 返回DTO（转换为展示数据）
    return &OrderResult{
        OrderID:           order.ID(),
        TotalAmount:       total,
        EstimatedDelivery: calculateEstimatedDelivery(cmd.ShippingAddress),
        NextSteps: []string{
            "请前往支付页面完成支付",
            "支付成功后订单将进入处理流程",
        },
    }, nil
}

// ============ 职责边界说明 ============
// ✅ 应用服务只负责编排，不包含业务逻辑：
// - 库存检查的业务逻辑在 InventoryCoordinator 领域服务中
// - 价格计算的业务逻辑在 PricingService 领域服务中
// - 订单创建的业务逻辑在 Order 聚合的工厂方法中
// - 应用服务只负责协调这些调用的顺序和错误处理
```

**关键产出**：
- ✅ **应用服务接口方法签名**：已明确（输入、输出、职责）
- ✅ **命令对象定义**：已明确（PlaceOrderCommand等）
- ✅ **DTO定义**：已明确（OrderResult等）
- ✅ **应用服务实现示例**：已明确（展示职责边界）

**文档更新**：`docs/ddd/4-战术设计/[context-name]/02-application-services.md`, `docs/ddd/4-战术设计/[context-name]/03-commands.md`

**需要您确认**：
1. 应用服务接口是否覆盖了所有用例？
2. 接口方法命名是否符合业务语言？
3. 命令对象是否包含所有必需的输入参数？
4. DTO是否满足展示需求？
5. 应用服务实现是否只负责编排（不包含业务逻辑）？

请逐项确认或提出修改建议。

### 2.3.3 应用服务接口设计检查清单

text
你：在完成应用服务接口定义后，进行设计质量检查。

**设计质量检查清单**：

| 检查项       | 说明                             | 验证结果 |
| ------------ | -------------------------------- | -------- |
| **职责验证** | 只负责用例编排，不包含业务逻辑   | ✅ 符合   |
| **组织方式** | 按聚合根组织，一个聚合一个文件   | ✅ 符合   |
| **接口设计** | 一个用例对应一个方法             | ✅ 符合   |
| **输入输出** | 使用Command/Query和DTO           | ✅ 符合   |
| **依赖管理** | 依赖领域服务接口，不依赖具体实现 | ✅ 符合   |
| **事务管理** | 管理事务边界（一个用例一个事务） | ✅ 符合   |
| **错误处理** | 返回error，不panic               | ✅ 符合   |
| **领域事件** | 在用例完成后发布领域事件         | ✅ 符合   |

**文档更新**：`docs/ddd/4-战术设计/[context-name]/02-application-services.md`

**下一步**：应用服务接口定义完成，可以进入领域服务接口识别与定义（阶段2.4）。

---

## 2.4 领域服务接口识别与定义（关键决策点2.3：确定Domain Service接口）

**目标**：系统化识别和定义领域服务接口，确保跨聚合逻辑和复杂业务规则得到正确封装

**参考文档**：`@.cursor/rules/ddd-100-domain-service.mdc`

**工作方式**：使用四步分析法从业务流程中提取领域服务接口

### 2.4.1 判断是否需要领域服务

**判断标准表**：

| 场景                 | 示例                                       | 是否需要领域服务 | 理由                   |
| -------------------- | ------------------------------------------ | ---------------- | ---------------------- |
| **跨聚合的业务逻辑** | 订单支付后更新库存状态                     | ✅ 需要           | 涉及多个聚合，需要协调 |
| **复杂的业务规则**   | 根据用户等级、优惠券、促销活动计算最终价格 | ✅ 需要           | 规则复杂，涉及多个实体 |
| **与外部系统交互**   | 调用第三方支付、物流、短信服务             | ✅ 需要           | 需要隔离外部依赖       |
| **单一聚合内部逻辑** | 订单添加商品项                             | ❌ 不需要         | 属于聚合方法           |
| **简单的数据转换**   | 地址格式化显示                             | ❌ 不需要         | 可能是值对象方法       |

**核心判断原则**：
1. **不属于任何聚合的职责**：业务逻辑涉及多个聚合
2. **需要协调多个聚合**：逻辑分散在不同聚合中
3. **需要外部系统交互**：调用第三方服务或基础设施

### 2.4.1.1 用例协调点分析

text
你：现在分析 CheckoutCart 用例，识别需要领域服务的场景。

**用例流程回顾**：
1. 获取购物车内容 [Cart聚合]
2. 检查商品库存 [Inventory聚合] ← 🟡 协调点
3. 计算订单总价 [多个规则] ← 🟡 协调点
4. 创建订单 [Order聚合]
5. 预留库存 [Inventory聚合] ← 🟡 协调点
6. 初始化支付 [外部系统] ← 🟡 协调点
7. 清空购物车 [Cart聚合]
8. 发送通知 [外部系统] ← 🟡 协调点

**协调点分析**：
- **协调点1：库存检查** → 涉及Cart和Inventory两个聚合 → ✅ 需要领域服务
- **协调点2：价格计算** → 涉及商品、优惠券、会员、促销等多个规则 → ✅ 需要领域服务
- **协调点3：预留库存** → 涉及Order和Inventory两个聚合 → ✅ 需要领域服务
- **协调点4：支付初始化** → 与外部支付系统交互 → ✅ 需要领域服务
- **协调点5：发送通知** → 与外部通知系统交互 → ✅ 需要领域服务

**需要您确认**：
1. 这些协调点是否都识别正确？
2. 是否有遗漏的协调点？
3. 是否有误判的协调点（实际不需要领域服务）？

请确认或提出修改建议。

### 2.4.2 四步分析法识别领域服务接口

**方法说明**：使用四步分析法系统化识别和定义领域服务接口（参考 `@.cursor/rules/ddd-100-domain-service.mdc`）

**四步流程概览**：
1. **步骤1**：分析业务流程中的"协调点"（标记涉及多个聚合或外部系统的操作）
2. **步骤2**：识别每个协调点是否需要领域服务（使用判断标准表）
3. **步骤3**：定义服务接口的输入和输出（使用领域对象）
4. **步骤4**：确定接口粒度（单一职责验证）

### 2.4.2.1 步骤1：分析业务流程中的"协调点"

text
你：基于协调点分析，现在使用四步分析法识别领域服务接口。

**已识别的协调点**：
1. 🟡 **库存协调**：涉及Cart和Inventory聚合
2. 🟡 **价格计算**：涉及商品、优惠券、会员、促销等多个规则
3. 🟡 **库存预留**：涉及Order和Inventory聚合
4. 🟡 **支付处理**：与外部支付系统交互
5. 🟡 **通知发送**：与外部通知系统交互

**下一步**：进入步骤2，判断每个协调点是否需要领域服务。

### 2.4.2.2 步骤2：识别每个协调点是否需要领域服务

text
你：现在判断每个协调点是否需要领域服务。

**判断结果**：

| 协调点   | 涉及内容                  | 是否需要领域服务 | 判断理由                   |
| -------- | ------------------------- | ---------------- | -------------------------- |
| 库存协调 | Cart聚合 + Inventory聚合  | ✅ 需要           | 跨聚合操作，需要协调       |
| 价格计算 | 商品、优惠券、会员、促销  | ✅ 需要           | 复杂业务规则，涉及多个实体 |
| 库存预留 | Order聚合 + Inventory聚合 | ✅ 需要           | 跨聚合操作，需要事务性     |
| 支付处理 | 外部支付系统              | ✅ 需要           | 外部系统交互，需要隔离     |
| 通知发送 | 外部通知系统              | ✅ 需要           | 外部系统交互，需要隔离     |

**需要您确认**：
1. 这个判断是否准确？
2. 是否有协调点可以合并到聚合方法中？

请确认或提出修改建议。

### 2.4.2.3 步骤3：定义服务接口的输入和输出

text
你：现在为每个需要领域服务的协调点定义接口契约。

**领域服务接口汇总表**：

| 领域服务名称                | 职责         | 接口方法                                                           | 输入                                           | 输出                                       | 文件位置                                      |
| --------------------------- | ------------ | ------------------------------------------------------------------ | ---------------------------------------------- | ------------------------------------------ | --------------------------------------------- |
| **InventoryCoordinator**    | 库存协调服务 | CheckStockAvailability, ReserveStockForOrder, ReleaseReservedStock | CartItem列表, OrderID, ReservationID           | StockCheckResult, ReservationResult, error | `domain/services/inventory_coordinator.go`    |
| **PricingCalculator**       | 价格计算服务 | CalculateOrderTotal, CalculateShippingFee                          | OrderItem列表, CustomerTier, Coupon, Promotion | OrderTotal, ShippingFee                    | `domain/services/pricing_calculator.go`       |
| **PaymentProcessor**        | 支付处理服务 | CreatePaymentOrder, QueryPaymentStatus, ProcessRefund              | OrderID, Money, PaymentMethod                  | PaymentOrder, PaymentStatus, RefundResult  | `domain/services/payment_processor.go`        |
| **NotificationCoordinator** | 通知协调服务 | SendOrderConfirmation, SendInventoryAlert                          | Order, Customer                                | error                                      | `domain/services/notification_coordinator.go` |

**接口设计示例**：

```go
// 1. 库存协调服务 - 负责跨聚合的库存操作
type InventoryCoordinator interface {
    // CheckStockAvailability 批量检查多个商品的库存
    // 输入：购物车商品列表
    // 输出：库存检查结果（每个商品的可用数量）
    CheckStockAvailability(ctx context.Context, items []CartItem) (StockCheckResult, error)
    
    // ReserveStockForOrder 为订单预留库存（涉及多个商品）
    // 输入：订单ID、订单项列表
    // 输出：预留结果（预留ID、预留的商品列表）
    ReserveStockForOrder(ctx context.Context, orderID OrderID, items []OrderItem) (ReservationResult, error)
    
    // ReleaseReservedStock 释放预留的库存（支付失败等场景）
    // 输入：预留ID
    // 输出：释放结果
    ReleaseReservedStock(ctx context.Context, reservationID string) error
}

// 2. 定价计算服务 - 复杂的价格计算规则
type PricingCalculator interface {
    // CalculateOrderTotal 计算订单总价（考虑多种规则）
    // 输入：商品列表、客户等级、优惠券、促销活动
    // 输出：订单总价（包含商品总额、折扣、运费、应付总额）
    CalculateOrderTotal(
        ctx context.Context,
        items []PricedItem,
        customerTier CustomerTier,
        coupons []CouponCode,
        promotions []Promotion,
    ) (OrderTotal, error)
    
    // CalculateShippingFee 计算运费（基于地址、重量、体积）
    // 输入：送货地址、商品列表
    // 输出：运费金额
    CalculateShippingFee(
        ctx context.Context,
        address ShippingAddress,
        items []ShippingItem,
    ) (ShippingFee, error)
}

// 3. 支付处理服务 - 与外部支付系统交互
type PaymentProcessor interface {
    // CreatePaymentOrder 创建支付订单
    // 输入：订单ID、金额、支付方式、客户信息
    // 输出：支付订单（包含支付ID、支付链接）
    CreatePaymentOrder(
        ctx context.Context,
        orderID OrderID,
        amount Money,
        paymentMethod PaymentMethod,
        customerInfo CustomerInfo,
    ) (PaymentOrder, error)
    
    // QueryPaymentStatus 查询支付状态
    // 输入：支付ID
    // 输出：支付状态
    QueryPaymentStatus(ctx context.Context, paymentID string) (PaymentStatus, error)
    
    // ProcessRefund 退款处理
    // 输入：支付ID、退款金额
    // 输出：退款结果
    ProcessRefund(ctx context.Context, paymentID string, amount Money) (RefundResult, error)
}

// 4. 通知协调服务 - 发送各种通知
type NotificationCoordinator interface {
    // SendOrderConfirmation 发送订单确认通知
    // 输入：订单、客户
    // 输出：发送结果
    SendOrderConfirmation(
        ctx context.Context,
        order *Order,
        customer *Customer,
    ) error
    
    // SendInventoryAlert 发送库存预警通知
    // 输入：商品ID、当前库存、预警阈值
    // 输出：发送结果
    SendInventoryAlert(
        ctx context.Context,
        productID ProductID,
        currentStock int,
        threshold int,
    ) error
}
```

**关键产出**：
- ✅ **领域服务接口清单**：确定了4个领域服务接口
- ✅ **每个接口的方法签名**：已明确（输入、输出、职责）
- ✅ **接口文件位置**：已明确（`domain/services/`）

**文档更新**：`docs/ddd/4-战术设计/[context-name]/06-domain-services.md`

**需要您确认**：
1. 领域服务接口是否覆盖了所有协调点？
2. 接口方法命名是否符合业务语言？
3. 输入输出是否使用领域对象（而非原始类型）？
4. 接口粒度是否合适（单一职责）？

请确认或提出修改建议。

### 2.4.2.4 步骤4：确定接口粒度（单一职责验证）

text
你：现在验证每个领域服务接口的粒度是否合适。

**接口粒度检查**：

| 领域服务                    | 职责数量                            | 是否单一职责 | 建议                     |
| --------------------------- | ----------------------------------- | ------------ | ------------------------ |
| **InventoryCoordinator**    | 3个方法（检查、预留、释放）         | ✅ 是         | 都围绕库存协调，职责清晰 |
| **PricingCalculator**       | 2个方法（计算总价、计算运费）       | ✅ 是         | 都围绕价格计算，职责清晰 |
| **PaymentProcessor**        | 3个方法（创建支付、查询状态、退款） | ✅ 是         | 都围绕支付处理，职责清晰 |
| **NotificationCoordinator** | 2个方法（订单确认、库存预警）       | ✅ 是         | 都围绕通知发送，职责清晰 |

**接口设计原则验证**：

✅ **原则1：使用领域语言**
- 好的：`ReserveStockForOrder`（使用业务术语）
- 不好的：`LockItems`（使用技术术语）

✅ **原则2：输入输出使用领域对象**
- 好的：`CalculateOrderTotal(items []OrderItem, customer CustomerTier) (OrderTotal, error)`
- 不好的：`Calculate(items []map[string]interface{}) (float64, error)`

✅ **原则3：单一职责**
- 好的：每个服务只做一件事（库存协调、价格计算、支付处理、通知发送）
- 不好的：一个服务做多件事（如：既处理库存又处理支付）

**需要您确认**：
1. 接口粒度是否合适？
2. 是否有职责混杂的服务需要拆分？
3. 是否有功能相似的服务可以合并？

请确认或提出修改建议。

### 2.4.3 领域服务接口设计检查清单

text
你：在完成领域服务接口定义后，进行设计质量检查。

**设计质量检查清单**：

| 检查项           | 说明                             | 验证结果         |
| ---------------- | -------------------------------- | ---------------- |
| **职责验证**     | 业务逻辑涉及多个聚合或外部系统   | ✅ 所有服务都符合 |
| **单一职责**     | 每个接口只做一件事               | ✅ 所有服务都符合 |
| **无状态**       | 服务本身不维护业务状态           | ✅ 所有服务都符合 |
| **使用领域语言** | 方法名和参数使用业务术语         | ✅ 所有服务都符合 |
| **输入明确**     | 参数使用领域对象（实体、值对象） | ✅ 所有服务都符合 |
| **输出明确**     | 返回领域对象或明确的错误         | ✅ 所有服务都符合 |
| **可测试**       | 接口易于模拟和测试               | ✅ 所有服务都符合 |
| **可替换**       | 不同实现可替换（如：Mock实现）   | ✅ 所有服务都符合 |

**文档更新**：`docs/ddd/4-战术设计/[context-name]/06-domain-services.md`

**下一步**：领域服务接口定义完成，可以进入应用层协调逻辑设计。

---

## 2.5 Ports接口设计（关键决策点2.2：确定对外服务接口）

text
你：现在设计每个上下文的对外服务接口（Ports）。

**Ports设计原则**（参考 `@.cursor/rules/ddd-3-context-ports.mdc`）：
- 使用四步分析法确定端口内容
- 接口定义在调用方领域（依赖倒置）
- 通过Ports暴露功能，隐藏内部实现细节

**Ports接口汇总表**：

| 上下文    | Ports服务接口      | 接口方法                   | 文件位置                                |
| --------- | ------------------ | -------------------------- | --------------------------------------- |
| Order     | IOrderService      | PlaceOrder, CancelOrder    | `ports/services/order_service.go`       |
| Order     | IOrderQueryService | GetOrderDetail, ListOrders | `ports/services/order_query_service.go` |
| Inventory | IInventoryService  | ReserveStock, ReleaseStock | `ports/services/inventory_service.go`   |
| Cart      | ICartService       | AddItem, RemoveItem, Clear | `ports/services/cart_service.go`        |

**关键产出**：
- ✅ **每个上下文的对外服务接口**：已明确
- ✅ **每个接口的方法列表**：已明确
- ✅ **Ports文件位置**：已明确

**文档更新**：`docs/ddd/4-战术设计/[context-name]/09-ports-interfaces.md`

**需要您确认**：
1. Ports接口是否覆盖了所有对外服务需求？
2. 接口方法命名是否符合业务语言？
3. 是否有遗漏的Ports接口？

请确认或提出修改建议。

---

## 2.6 领域层逻辑设计

text
你：现在深入探讨 CheckoutCart 在领域层的逻辑：

**输入**：用户ID、购物车ID、支付方式、送货地址、优惠券（可选）
**处理**：验证库存→计算总价→创建订单→初始化支付→清空购物车
**输出**：订单ID、支付信息、预计送达时间

**需要您确认**：
1. 这个接口是否覆盖了所有业务需求？
2. 是否有遗漏的输入参数？
3. 输出结果是否满足后续操作需要？

请逐项确认或提出修改建议。

---

## 2.7 领域层逻辑详细设计

**目标**：深入设计领域层的业务逻辑，明确聚合根交互和领域服务调用

**参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`

**工作方式**：基于用例流程，设计聚合根方法和领域服务调用

**关键产出**（代码生成前驱条件）：
- ✅ **聚合根方法签名**：每个聚合根方法的具体签名（参数、返回值、错误类型）
- ✅ **聚合根工厂方法逻辑**：工厂方法的具体创建步骤和验证规则
- ✅ **领域服务业务逻辑**：每个领域服务方法的具体业务逻辑（算法、规则、执行步骤）
- ✅ **领域事件触发时机**：每个领域事件在哪个聚合的哪个方法中触发
- ✅ **领域事件携带数据**：每个领域事件携带哪些数据
- ✅ **领域事件订阅者**：每个领域事件的订阅者列表

text
你：现在我们深入探讨 CheckoutCart 在领域层的逻辑：

**聚合根交互**（通过聚合根方法，参考阶段4.3.1聚合对外服务方式）：
1. **Cart聚合**：
   - 调用 `Cart.GetItems()` 获取商品列表（聚合根方法）
   - 调用 `Cart.Clear()` 清空购物车（聚合根方法）
2. **Order聚合**：
   - 调用 `NewOrder()` 工厂方法创建订单（工厂方法，参考阶段4.3.1方式2）
   - 调用 `Order.AddItem()` 添加订单项（聚合根方法，注意：计算总价通过PricingCalculator领域服务）
   - 调用 `Order.ConfirmPayment()` 确认支付（聚合根方法，会发布OrderPaid事件）
3. **Inventory聚合**：
   - 检查库存（通过InventoryCoordinator领域服务）
   - 调用 `InventoryItem.Reserve()` 预留库存（聚合根方法）

**领域服务调用**（参考阶段2.4中定义的接口）：
1. **InventoryCoordinator**：检查库存、预留库存、释放库存
2. **PricingCalculator**：计算订单总价、计算运费
3. **PaymentProcessor**：创建支付订单、查询支付状态
4. **NotificationCoordinator**：发送订单确认通知

**值对象约束**：
- Money：不能为负数，支持货币转换
- Address：需要验证格式，支持国际地址
- PaymentMethod：不同支付方式有不同验证规则

**业务规则**：
1. 库存检查规则：预售商品允许负库存吗？
2. 价格计算规则：优惠券和会员折扣的叠加顺序？
3. 地址验证规则：是否支持货到付款地区的限制？

**聚合设计要点**（参考阶段4.3聚合代码生成模式）：
- ✅ **Rich Domain Model**：业务逻辑封装在聚合内部，避免贫血模型
- ✅ **聚合根方法**：通过聚合根方法暴露业务操作，维护不变条件
- ✅ **工厂方法**：复杂创建逻辑使用工厂方法
- ✅ **领域事件**：状态变化时发布领域事件（如OrderPaid事件）

**聚合根方法签名设计**（代码生成前驱条件）：
- **Order聚合根方法**：
  - `AddItem(productID ProductID, quantity int, unitPrice Money) error`
  - `ConfirmPayment(paymentID string, amount Money) error`
  - `Cancel(reason string) error`
- **Inventory聚合根方法**：
  - `Reserve(quantity int) error`
  - `Release(quantity int) error`
  - `Deduct(quantity int) error`
- **Cart聚合根方法**：
  - `AddItem(productID ProductID, quantity int) error`
  - `RemoveItem(productID ProductID) error`
  - `Clear() error`

**领域服务业务逻辑设计**（代码生成前驱条件）：
- **PricingCalculator.CalculateOrderTotal() 业务逻辑**：
  1. 获取商品基础价格（调用ProductRepository）
  2. 计算商品总额
  3. 获取客户等级折扣（调用CustomerRepository）
  4. 计算会员折扣
  5. 计算优惠券折扣（如果提供）
  6. 应用业务规则：会员折扣和优惠券不能叠加，取最大
  7. 返回最终价格
- **InventoryCoordinator.CheckStockAvailability() 业务逻辑**：
  1. 遍历商品列表
  2. 查询每个商品的库存（调用InventoryRepository）
  3. 检查库存是否充足
  4. 返回检查结果

**领域事件触发时机设计**（代码生成前驱条件）：
- **OrderCreated事件**：
  - 触发时机：Order聚合的NewOrder()工厂方法成功创建订单后
  - 携带数据：OrderID, CustomerID, TotalAmount, CreatedAt
  - 订阅者：InventoryService（预留库存）、NotificationService（发送通知）
- **OrderPaid事件**：
  - 触发时机：Order聚合的ConfirmPayment()方法成功确认支付后
  - 携带数据：OrderID, PaymentID, Amount, PaidAt
  - 订阅者：ShippingService（安排发货）、NotificationService（发送支付确认）

请逐一确认这些业务规则的具体细节。

---

## 2.8 应用层协调逻辑设计

text
你：在应用层，CheckoutCart需要协调多个聚合和领域服务：

**协调步骤**（使用已定义的领域服务接口和聚合根方法）：
1. 开始事务
2. 调用CartRepository获取购物车
3. 调用**InventoryCoordinator.CheckStockAvailability()**检查库存（使用领域服务）
4. 调用**PricingCalculator.CalculateOrderTotal()**计算价格（使用领域服务）
5. 调用**NewOrder()**工厂方法创建订单（聚合工厂方法，参考阶段4.3.1方式2）
6. 调用OrderRepository保存订单
7. 调用**InventoryCoordinator.ReserveStockForOrder()**预留库存（使用领域服务）
8. 调用**PaymentProcessor.CreatePaymentOrder()**初始化支付（使用领域服务）
9. 获取并发布领域事件（从Order聚合获取OrderCreated事件，参考阶段4.3.1方式3）
10. 调用**NotificationCoordinator.SendOrderConfirmation()**发送通知（使用领域服务）
11. 提交事务

**错误处理**：
- 步骤3失败（库存检查）：返回库存不足错误，回滚
- 步骤4失败（价格计算）：返回价格计算失败错误，回滚
- 步骤6失败（库存预留）：返回库存预留失败错误，回滚订单创建
- 步骤7失败（支付初始化）：返回支付初始化失败错误，回滚订单创建和库存预留
- 步骤9失败（通知发送）：记录日志但不影响主流程（通知失败不影响订单创建）

**事务管理**（代码生成前驱条件）：
- **事务边界**：整个PlaceOrder用例在一个事务中
- **回滚策略**：
  - 库存预留失败 → 删除已创建的订单
  - 支付初始化失败 → 删除订单 + 释放库存
  - 通知发送失败 → 不回滚（记录日志）
- **隔离级别**：READ COMMITTED（读已提交）
- **超时设置**：30秒

**一致性考虑**：
- 订单和库存的最终一致性如何保证？
- 支付失败时，预留的库存如何处理？

**仓储方法需求**（代码生成前驱条件）：
- **OrderRepository需要的方法**：
  - `FindByID(ctx context.Context, id OrderID) (*Order, error)`
  - `Save(ctx context.Context, order *Order) error`
  - `Delete(ctx context.Context, id OrderID) error`
  - `FindByCustomerID(ctx context.Context, customerID CustomerID) ([]*Order, error)`
  - `FindByStatus(ctx context.Context, status OrderStatus) ([]*Order, error)`
- **CartRepository需要的方法**：
  - `FindByID(ctx context.Context, id CartID) (*Cart, error)`
  - `Save(ctx context.Context, cart *Cart) error`
  - `Clear(ctx context.Context, id CartID) error`

请确认这个协调逻辑是否合理。

---

## 2.9 逻辑确认与调整

text
你：根据您的反馈，我更新了内部逻辑：

**修改点记录**：
1. 库存检查改为**两步验证**：先快速检查，创建订单时再次确认
2. 价格计算**固定顺序**：先会员折扣，再优惠券，最后满减
3. 添加**地址校验服务**：调用外部API验证地址有效性

**未决问题**：
1. 预售商品的库存管理策略？
2. 支付超时后的自动取消时间？
3. 订单创建失败时的补偿机制？

请对这些未决问题提供决策意见。

---

## 检查清单

- [ ] 应用服务汇总设计完成（阶段2.1）
- [ ] 应用层接口详细设计完成（阶段2.3）
- [ ] 领域服务接口识别完成（阶段2.4）
- [ ] Ports接口设计完成（阶段2.5）
- [ ] 领域层逻辑详细设计完成（阶段2.7）
- [ ] 应用层协调逻辑设计完成（阶段2.8）
- [ ] 所有文档已更新
- [ ] 对话进度已更新

---

## 下一步

完成阶段2后，进入阶段3：接口契约详细定义（参考 `@.cursor/rules/ddd-auto-03-interface-contracts.mdc`）
