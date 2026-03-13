---
alwaysApply: false
---
# DDD 第五阶段步骤2.2：行为分配与责任确定

## 输出约定

本阶段输出写入 `docs/ddd.md` 第5部分（领域建模）。输入从同文件第5部分读取。

---

## 输入材料（从步骤1获得，见 ddd.md 第5部分）
- **动词清单**：用例中提取的所有动作和行为
- **名词清单**：用例中提取的所有名词和名词短语（已分类）

## 示例输入（电商订单系统）
```
动词清单：
- 浏览商品、添加商品、移出购物车、下单、选择地址、
  选择支付方式、计算总价、扣减库存、生成订单、
  发送确认邮件、取消订单、修改订单

名词清单（已分类）：
- 实体：用户、订单、商品、库存
- 值对象：地址、价格、时间段
```

---

## 行为分配与责任确定方法

### 第一步：行为归类
针对每个动词问：
1. "谁最了解执行这个行为所需的信息？"
2. "这个行为主要影响谁的状态？"
3. "这个行为简单还是复杂？"

### 第二步：分配原则

#### 2.1 聚合根/实体 vs 领域服务的核心区别

| 维度         | 聚合根/实体                                | 领域服务                                       |
| ------------ | ------------------------------------------ | ---------------------------------------------- |
| **状态性**   | ✅ 有状态（代表业务概念在某个时间点的状态） | ✅ 无状态（纯操作或计算过程）                   |
| **身份标识** | ✅ 有唯一ID                                 | ❌ 无身份标识                                   |
| **核心职责** | ✅ 封装状态，守护不变条件                   | ✅ 协调多个领域对象，实现跨聚合业务规则         |
| **生命周期** | ✅ 有创建、修改、持久化、归档的生命周期     | ❌ 无生命周期（方法调用时"出生"，执行完"消失"） |

**设计本质**：
- **聚合根/实体 = "事物"**：可被指代、跟踪和管理的具体事物，状态必须持久化
- **领域服务 = "活动/能力"**：代表业务能力或过程，只负责执行逻辑，不记住结果

#### 2.2 分配给实体
**条件**：
- 行为主要修改实体自身状态
- 行为所需信息主要在实体内部
- 行为逻辑相对简单

**示例**：
```
"计算订单总价" → 分配给[订单]实体
  理由：订单知道所有订单项和价格
"修改配送地址" → 分配给[订单]实体
  理由：地址是订单的属性
```

**代码示例**：
```go
// 聚合根（有状态）
type Task struct {
    id TaskID
    status TaskStatus  // 状态字段
    assignee AgentID   // 状态字段
}

// 行为会改变自身状态
func (t *Task) Start() error {
    if t.status != TaskStatusPending {
        return errors.New("任务当前状态不可开始")
    }
    t.status = TaskStatusRunning  // 修改状态
    return nil
}
```

#### 2.3 分配给领域服务
**条件**：
- 行为涉及多个实体协调
- 行为需要访问外部资源
- 行为逻辑复杂且不属于任何实体的核心职责
- 行为需要跨聚合操作

**示例**：
```
"检查库存可用性" → 分配给[库存服务]
  理由：需要检查多个商品的库存
"应用促销规则" → 分配给[促销计算服务]
  理由：需要访问用户历史、促销活动等多方信息
"扣减库存" → 分配给[库存服务]
  理由：需要原子性地更新多个商品库存
```

**代码示例**：
```go
// 领域服务（无状态）
type TaskAssignmentService struct {
    // ✅ 正确：只有依赖，无状态字段
    agentRepo AgentRepository
    taskRepo TaskRepository
}

func (s *TaskAssignmentService) AssignTaskToOptimalAgent(
    task *Task,
    availableAgents []Agent,
) error {
    // 1. 计算最优Agent（无状态计算）
    optimalAgent := s.calculateOptimalAgent(availableAgents, task.Requirements())
    
    // 2. 调用聚合根方法改变状态（状态变化在Task内部）
    return task.AssignTo(optimalAgent)
    
    // 3. 服务自身不保留任何数据
}
```

#### 2.4 关键陷阱

**陷阱1：将聚合根的状态放入领域服务**
```go
// ❌ 错误：在领域服务中存储状态
type TaskAssignmentService struct {
    assignmentHistory map[TaskID]AgentID  // ❌ 应该属于Task聚合根
    agentLoads map[AgentID]int            // ❌ 应该属于Agent聚合根
}

// ✅ 正确：状态在聚合根内
type Task struct {
    assignmentHistory []AssignmentRecord  // ✅ 状态在聚合根内
}
```

**陷阱2：将跨聚合逻辑放入聚合根**
```go
// ❌ 错误：在聚合根中实现跨聚合逻辑
func (t *Task) AssignToOptimalAgent(agents []Agent) error {
    // ❌ 涉及多个聚合的复杂逻辑应该在领域服务中
}

// ✅ 正确：跨聚合逻辑在领域服务中
type TaskAssignmentService struct {
    // 协调多个聚合完成业务逻辑
}
```

### 第三步：绘制行为映射
创建行为-责任映射表：

| 行为             | 分配对象   | 理由                         |
| ---------------- | ---------- | ---------------------------- |
| 添加商品到购物车 | 购物车实体 | 购物车管理自己的商品列表     |
| 计算订单总价     | 订单实体   | 订单知道所有明细和价格       |
| 验证支付信息     | 支付服务   | 需要与外部支付网关交互       |
| 扣减库存         | 库存服务   | 需要原子性地更新多个商品库存 |
| 发送确认邮件     | 通知服务   | 需要外部邮件系统集成         |
| 取消订单         | 订单实体   | 订单管理自己的生命周期       |

### 第四步：验证分配合理性
**检查清单**：
- [ ] 实体是否过于臃肿？（一个实体承担太多职责）
- [ ] 领域服务是否过于复杂？（一个服务做太多事情）
- [ ] 行为分配是否符合单一职责原则？
- [ ] 行为分配是否符合信息专家模式？（谁拥有信息谁负责）

---

## 输出结果

### 行为责任矩阵
| 用例步骤         | 分配对象            | 方法名称                    | 所需参数     |
| ---------------- | ------------------- | --------------------------- | ------------ |
| 添加商品到购物车 | ShoppingCart        | addItem(product, quantity)  | 商品、数量   |
| 计算订单总价     | Order               | calculateTotal()            | 无           |
| 应用优惠券       | Order               | applyCoupon(couponCode)     | 优惠券码     |
| 扣减库存         | InventoryService    | deduct(productId, quantity) | 商品ID、数量 |
| 验证支付         | PaymentService      | validate(paymentInfo)       | 支付信息     |
| 发送通知         | NotificationService | sendEmail(user, content)    | 用户、内容   |

### 领域服务清单
**领域服务列表**：
```
- 库存服务（InventoryService）: 负责库存检查和扣减
- 价格计算服务（PricingService）: 负责计算折扣和总价
- 支付服务（PaymentService）: 负责与外部支付网关交互
- 通知服务（NotificationService）: 负责发送邮件和通知
```

### 实体行为清单
**订单实体行为**：
```
- calculateTotal(): 计算订单总价
- applyCoupon(couponCode): 应用优惠券
- cancel(): 取消订单
- updateShippingAddress(address): 更新配送地址
- addOrderItem(product, quantity): 添加订单项
```

**购物车实体行为**：
```
- addItem(product, quantity): 添加商品
- removeItem(productId): 移除商品
- clear(): 清空购物车
- getTotal(): 获取购物车总价
```

---

## 质量检查清单

### ✅ 完整性检查
- [ ] 所有动词都被分配了吗？
- [ ] 每个行为都有明确的归属吗？
- [ ] 是否有未分配的行为？

### ✅ 合理性检查
- [ ] 行为分配是否符合信息专家模式？
- [ ] 实体是否过于臃肿？
- [ ] 领域服务是否职责单一？
- [ ] 是否有"全能实体"或"全能服务"？

### ✅ 一致性检查
- [ ] 相似行为是否分配到相似的对象？
- [ ] 行为命名是否一致？
- [ ] 参数设计是否合理？

### ✅ 实用性检查
- [ ] 行为分配是否便于实现？
- [ ] 行为分配是否便于测试？
- [ ] 行为分配是否便于扩展？

---

## 执行工作坊指南（行为分配部分）

### 工作坊流程
```
1. 准备阶段（30分钟）
   - 回顾步骤1的输出材料（动词清单）
   - 回顾步骤2.1的输出材料（名词分类）
   - 准备白板、便利贴、标记笔

2. 行为归类（45分钟）
   - 分析每个动词的行为特征
   - 识别行为的主要影响对象
   - 判断行为复杂度

3. 责任分配（45分钟）
   - 应用分配原则（实体 vs 领域服务）
   - 创建行为-责任映射表
   - 验证分配合理性

4. 输出整理（30分钟）
   - 整理行为责任矩阵
   - 整理领域服务清单
   - 整理实体行为清单
```

### 角色分工
- **主持人**：引导讨论，控制时间，确保产出质量
- **记录员**：记录讨论结果，整理输出材料
- **领域专家**：提供业务知识，澄清业务概念
- **技术专家**：提供技术视角，评估实现可行性

### 工具和模板
- **白板模板**：预先绘制好的模板，包含行为分配区域
- **便利贴颜色**：
  - 蓝色：实体行为（分配给实体）
  - 橙色：领域服务行为（分配给领域服务）
  - 紫色：外部系统行为（分配给外部适配器）
- **数字工具**：Miro、Figma、Jamboard 等协作工具

### 常见问题与解决方案

#### 问题1：行为归属不明确
**场景**：一个行为涉及多个实体，不知道分配给谁

**解决方案**：
1. 识别行为的主要目标（主要影响谁的状态）
2. 识别行为所需的主要信息（谁拥有这些信息）
3. 如果仍然不明确，考虑创建领域服务

#### 问题2：实体过于臃肿
**场景**：一个实体承担太多行为，变得难以维护

**解决方案**：
1. 识别可以提取为值对象的行为
2. 识别可以提取为领域服务的行为
3. 考虑拆分实体（如果职责过多）

#### 问题3：领域服务过于复杂
**场景**：一个领域服务做太多事情，变得难以测试

**解决方案**：
1. 识别可以拆分的子行为
2. 创建更细粒度的领域服务
3. 使用策略模式或模板方法模式

---

## 最佳实践

### 1. 信息专家模式
**原则**：将行为分配给拥有执行该行为所需信息的对象

**示例**：
```
✅ 正确：订单计算总价（订单知道所有订单项和价格）
❌ 错误：购物车计算订单总价（购物车不知道订单项详情）
```

### 2. 单一职责原则
**原则**：每个对象只负责一个职责

**示例**：
```
✅ 正确：库存服务只负责库存管理
❌ 错误：库存服务既负责库存管理，又负责价格计算
```

### 3. 依赖倒置原则
**原则**：高层模块不依赖低层模块，两者都依赖抽象

**示例**：
```
✅ 正确：订单通过接口依赖支付服务
❌ 错误：订单直接依赖具体的支付实现
```

### 4. 开闭原则
**原则**：对扩展开放，对修改关闭

**示例**：
```
✅ 正确：通过策略模式支持多种支付方式
❌ 错误：每次新增支付方式都要修改订单代码
```

---

## 输出文档模板

### 行为责任矩阵模板
```markdown
## 行为责任矩阵

| 行为    | 分配对象 | 方法签名 | 参数    | 返回值    | 备注    |
| ------- | -------- | -------- | ------- | --------- | ------- |
| [行为1] | [对象1]  | [方法1]  | [参数1] | [返回值1] | [备注1] |
| [行为2] | [对象2]  | [方法2]  | [参数2] | [返回值2] | [备注2] |
```

### 领域服务清单模板
```markdown
## 领域服务清单

### [服务1]
- **职责**: [职责描述]
- **方法列表**:
  - [方法1]: [方法描述]
  - [方法2]: [方法描述]

### [服务2]
- **职责**: [职责描述]
- **方法列表**:
  - [方法1]: [方法描述]
  - [方法2]: [方法描述]
```

### 实体行为清单模板
```markdown
## 实体行为清单

### [实体1]
- **职责**: [职责描述]
- **行为列表**:
  - [行为1]: [行为描述]
  - [行为2]: [行为描述]

### [实体2]
- **职责**: [职责描述]
- **行为列表**:
  - [行为1]: [行为描述]
  - [行为2]: [行为描述]
```

---

## 领域服务接口定义方法

### 何时需要领域服务？

| 场景             | 示例                                       | 是否需要领域服务             |
| ---------------- | ------------------------------------------ | ---------------------------- |
| 跨聚合的业务逻辑 | 订单支付后更新库存状态                     | ✅ 需要                       |
| 复杂的业务规则   | 根据用户等级、优惠券、促销活动计算最终价格 | ✅ 需要                       |
| 与外部系统交互   | 调用第三方支付、物流、短信服务             | ✅ 需要                       |
| 单一聚合内部逻辑 | 订单添加商品项                             | ❌ 不需要（属于聚合方法）     |
| 简单的数据转换   | 地址格式化显示                             | ❌ 不需要（可能是值对象方法） |

### 领域服务接口定义依据

**三个核心原则**：
1. **不属于任何聚合的职责**：业务逻辑涉及多个聚合
2. **需要协调多个聚合**：逻辑分散在不同聚合中
3. **需要外部系统交互**：调用第三方服务或基础设施

### 从业务流程中提取领域服务接口

#### 四步分析法

**步骤1：分析业务流程中的"协调点"**
```
业务流程：结算购物车
步骤：
  1. 获取购物车（Cart聚合）
  2. 检查库存（Inventory聚合） ← 🟡 协调点：涉及Cart和Inventory
  3. 计算价格（涉及商品、优惠券、会员） ← 🟡 协调点：涉及多个规则
  4. 创建订单（Order聚合）
  5. 预留库存（Inventory聚合）
  6. 初始化支付（外部支付系统） ← 🟡 协调点：外部系统
```

**步骤2：识别每个协调点是否需要领域服务**
```go
// 协调点1：库存检查
// ❌ 不需要领域服务，可直接调用Inventory聚合的方法
if !inventory.HasStock(productID, quantity) {
    return errors.New("库存不足")
}

// 协调点2：价格计算
// ✅ 需要领域服务：涉及商品价格、会员折扣、优惠券、促销活动
type PricingService interface {
    CalculateTotal(cart *Cart, customer *Customer, coupon *Coupon) (Money, error)
}

// 协调点3：支付初始化  
// ✅ 需要领域服务：与外部支付系统交互
type PaymentService interface {
    InitiatePayment(order *Order) (PaymentResult, error)
}
```

**步骤3：定义服务接口的输入和输出**
```go
// ✅ 正确：输入输出清晰，使用领域对象
type PricingService interface {
    CalculateTotal(
        ctx context.Context,
        cart *entities.Cart,           // 购物车聚合
        customer *entities.Customer,   // 客户实体
        coupons []*valueobjects.Coupon // 优惠券值对象
    ) (valueobjects.OrderTotal, error) // 返回值对象
}

// ❌ 错误：输入输出不明确
type PricingService interface {
    CalculatePrice( /* 参数混杂 */ ) ( /* 返回混杂 */ )
}
```

**步骤4：确定接口粒度**
```go
// ✅ 粒度适中：单一职责
type PricingService interface {
    CalculateOrderTotal(order *Order) (Money, error)
}

// ❌ 粒度太粗：职责混杂
type ShoppingService interface {
    Checkout(order *Order) error       // 结算
    CalculatePrice(cart *Cart) Money   // 计算价格
    ValidateAddress(addr Address) bool // 验证地址
}
```

### 领域服务接口设计原则

#### 1. 使用领域语言
```go
// ✅ 好的：使用业务术语
type InventoryCoordinator interface {
    ReserveStockForOrder(orderID OrderID, items []OrderItem) error
}

// ❌ 不好的：使用技术术语
type InventoryManager interface {
    LockItems(orderID string, productList []string) error
}
```

#### 2. 输入输出使用领域对象
```go
// ✅ 正确：输入输出使用领域对象
type PricingCalculator interface {
    CalculateOrderTotal(
        items []OrderItem,      // 实体内的值对象
        customer CustomerTier,  // 值对象
    ) (OrderTotal, error)       // 值对象
}

// ❌ 错误：使用原始类型
type PriceCalculator interface {
    Calculate(items []map[string]interface{}) (float64, error)
}
```

#### 3. 单一职责
```go
// ✅ 好的：每个接口职责清晰
type InventoryCoordinator interface {
    // 只处理库存协调
    CheckAndReserveStock(items []CartItem) error
}

type PaymentProcessor interface {
    // 只处理支付
    ProcessPayment(order *Order) error
}

// ❌ 不好的：职责混杂
type OrderService interface {
    // 混杂了库存、支付、通知等多个职责
    Checkout(order *Order) error
    CalculatePrice(order *Order) Money
    SendNotification(order *Order) error
}
```

### 领域服务接口定义示例

```go
// 领域层：domain/services/inventory_service.go
package services

import (
    "context"
    "github.com/yourproject/domain/entities"
)

type InventoryService interface {
    // 检查库存是否充足
    CheckStock(ctx context.Context, productID string, quantity int) (bool, error)
    // 预留库存
    ReserveStock(ctx context.Context, productID string, quantity int) (reservationID string, err error)
    // 释放预留的库存
    ReleaseStock(ctx context.Context, reservationID string) error
}

// 领域层：domain/services/pricing_service.go
type PricingService interface {
    // 计算订单总价
    CalculateTotal(ctx context.Context, order *entities.Order, couponCode *string) (total entities.Money, err error)
}

// 领域层：domain/services/payment_service.go
type PaymentService interface {
    // 发起支付
    InitiatePayment(ctx context.Context, orderID string, amount entities.Money, paymentMethod entities.PaymentMethod) (paymentID string, err error)
    // 查询支付状态
    GetPaymentStatus(ctx context.Context, paymentID string) (status entities.PaymentStatus, err error)
}
```

### 领域服务接口设计检查清单

**职责验证**：
- [ ] **不属于任何聚合**：业务逻辑涉及多个聚合或外部系统
- [ ] **单一职责**：每个接口只做一件事
- [ ] **无状态**：服务本身不维护业务状态

**接口设计**：
- [ ] **使用领域语言**：方法名和参数使用业务术语
- [ ] **输入明确**：参数使用领域对象（实体、值对象）
- [ ] **输出明确**：返回领域对象或明确的错误
- [ ] **无副作用**：查询方法不应修改状态（除非是命令方法）

**实现考虑**：
- [ ] **可测试**：接口易于模拟和测试
- [ ] **可替换**：不同实现可替换（如：Mock实现）
- [ ] **依赖明确**：所需依赖在接口文档中说明

---

## 下一步

完成行为分配与责任确定后，进入步骤2.3：规则与约束建模（参考 `@.cursor/rules/ddd-5-2-3-rule-modeling.mdc`）