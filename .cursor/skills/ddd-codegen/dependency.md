---
alwaysApply: false
---
# DDD 领域依赖管理：7天实战指南

## 输出约定

本阶段所有输出（依赖分析报告、接口设计、DI 实现指南）统一写入 `docs/ddd.md` 第6部分，不单独成文件。

---

> **目标**：掌握DDD领域依赖管理，从依赖混乱到架构清晰的7天实践路径

## 📋 指南概览

### 🎯 核心价值
- **解决依赖混乱**：消除循环依赖、紧耦合、接口污染
- **提升架构质量**：边界清晰、职责分离、可独立测试
- **支撑业务演进**：灵活重构、易于扩展、降低维护成本

### ⏱️ 总体规划
- **总时长**：8天，每天2-4小时
- **适用场景**：中大型项目、微服务架构、复杂业务系统
- **预期收益**：减少50%+的耦合问题，提升30%+的可维护性

### 📚 前置准备
- [ ] DDD基础知识（实体、值对象、聚合、领域服务）
- [ ] Go语言基础（接口、依赖注入、错误处理）
- [ ] 项目代码访问权限
- [ ] 团队协作工具（白板、Mermaid图表）

---

## 🗺️ 第一步：依赖识别与分类（Day 1，2-3小时）

### 🎯 目标
识别项目中的所有领域依赖，建立依赖基线，为后续优化提供依据。

### 📋 核心逻辑
**依赖识别** → **模式选择** → **接口设计** → **实现**

为什么这个顺序更合理：
- 先识别问题，再选择解决方案，最后设计具体的技术实现
- 模式决定接口的设计方式（防腐层需要适配器，事件模式需要发布订阅）
- 接口是实现模式的工具，不是独立的步骤

---

### 📋 准备工作

#### 1. 收集领域信息
```bash
# 识别项目中的领域模块
find internal/modules -type d -name "*" | grep -v "/internal" | head -20

# 统计领域服务数量
find internal -name "*_service.go" | wc -l

# 查看依赖关系（粗略）
go mod graph | head -20
```

#### 2. 准备分析工具
- 白板或数字协作工具（Miro、Figma）
- 代码分析工具（GoLand、VS Code）
- 绘图工具（Mermaid、Draw.io）

### 🔍 核心分析方法

#### 1. 依赖矩阵分析
**工具**：依赖矩阵分析表

| 调用方    | 被调用方     | 依赖类型 | 调用频率 | 紧密度 | 业务理由                 | 潜在问题         |
| --------- | ------------ | -------- | -------- | ------ | ------------------------ | ---------------- |
| Order     | Inventory    | 能力依赖 | 高       | 高     | 创建订单时需要检查库存   | 同步调用影响性能 |
| Order     | Payment      | 能力依赖 | 高       | 中     | 下单后需要发起支付流程   | 支付失败处理复杂 |
| Order     | Shipping     | 通知依赖 | 中       | 低     | 支付完成后通知发货       | 异步通信可靠性   |
| Inventory | Notification | 通知依赖 | 低       | 低     | 库存不足时发送预警通知   | 通知风暴风险     |
| Payment   | Order        | 回调依赖 | 高       | 中     | 支付结果回调更新订单状态 | 回调超时处理     |
| User      | Order        | 数据依赖 | 中       | 低     | 用户查询订单历史和状态   | 数据一致性保证   |
| Shipping  | Order        | 状态依赖 | 中       | 低     | 物流状态更新同步到订单   | 状态同步延迟     |

**依赖类型定义**：
- **能力依赖**：调用方需要被调用方的业务能力
- **数据依赖**：调用方需要被调用方的数据
- **通知依赖**：调用方需要通知被调用方状态变化
- **结构依赖**：调用方依赖被调用方的内部结构

**紧密度评估标准**：
- **高**：实时交互，强一致性，同步调用，共享状态
- **中**：需要响应但可异步，最终一致性，松散耦合
- **低**：单向通知，完全异步，无需响应，事件驱动

#### 2. 依赖关系图绘制
**实践步骤**：

1. **绘制基础图**
   ```mermaid
   graph TD
       A[Order] --> B[Inventory]
       A --> C[Payment]
       A --> D[Shipping]
       B --> E[Notification]
       C --> A
       F[User] --> A
       D --> A
   ```

2. **添加依赖类型标记**
   ```mermaid
   graph TD
       A[Order] -->|能力依赖<br/>高频|B[Inventory]
       A -->|能力依赖<br/>同步|C[Payment]
       A -.->|通知依赖<br/>异步|D[Shipping]
       B -.->|通知依赖<br/>事件|E[Notification]
       C -.->|回调依赖<br/>异步|A
       F[User] -->|数据依赖<br/>查询|A
       D -.->|状态依赖<br/>事件|A
   ```

3. **计算领域指标**
   - **入度（被依赖度）**：Order(4), Inventory(1), Payment(1), Shipping(1), Notification(0), User(0)
   - **出度（依赖度）**：Order(3), Inventory(1), Payment(1), Shipping(1), Notification(0), User(1)
   - **核心领域**：Order（高入度+高出度）
   - **叶领域**：Notification, User（低依赖）
   - **稳定领域**：Order（高入度，低出度）

### ✅ 验收标准
- [ ] 识别出所有领域模块间的依赖关系
- [ ] 每个依赖都有明确的类型和频率标记
- [ ] 完成依赖关系图绘制
- [ ] 计算出入度指标，识别核心领域
- [ ] 生成依赖分析报告文档

### 📄 输出文档
写入 `docs/ddd.md` 第6部分（依赖分析报告）：

```markdown
# 依赖分析报告

## 领域模块清单
- Order：订单管理
- Inventory：库存管理
- Payment：支付管理
- Shipping：物流管理
- Graph：图结构管理

## 依赖矩阵
[依赖矩阵表格]

## 依赖关系图
[Mermaid图表]

## 关键发现
- 核心领域：Order（入度4，出度3）
- 潜在问题：Order与Inventory的强耦合
- 优化机会：Payment的回调依赖可改为事件驱动

## 下一步建议
- 优先优化Order与Inventory的依赖关系
- 考虑将回调依赖改为领域事件
- 为高频依赖设计专用接口
```

### ⚠️ 常见问题
- **依赖识别不全**：使用代码分析工具辅助识别
- **依赖类型判断困难**：参考调用频率和数据流向
- **图表绘制复杂**：从简单版本开始，逐步完善

---

## 🎯 第二步：依赖模式选择（Day 2，3-4小时）

### 🎯 目标
为每个依赖关系选择合适的DDD模式，实现解耦和灵活性。

### 📋 核心逻辑
**模式决定接口**：接口设计基于选择的模式，而不是独立设计

不同模式对应的接口设计：
- **应用层协调模式** → 协调器接口（编排多个服务）
- **领域服务协作模式** → 协作接口（领域服务间的协作）
- **值对象传递模式** → 无需接口（直接传递数据）
- **领域事件模式** → 事件接口（发布/订阅事件）
- **标识引用模式** → 仓储接口（按需加载）
- **防腐层模式** → 适配器接口（数据转换和隔离）

---

## 🚀 快速模式选择（推荐新手从这里开始）

### 第一步：识别依赖类型（花30分钟）

通过5个简单问题快速识别依赖类型：

#### 问自己5个简单问题

1. **需要立刻得到回复吗？**
   - 是：同步依赖（比如用户等待结果）
   - 否：异步依赖（后台处理，不着急）

2. **传递的数据格式一样吗？**
   - 一样：直接传递（比如传递一个任务列表）
   - 不一样：需要转换（比如对方的规则格式和你的不一样）

3. **需要记住这个关系吗？**
   - 要记住：长期关系（比如计划引用了哪些知识）
   - 不用记：临时关系（比如传递临时参数）

4. **需要找几个人帮忙？**
   - 1个人：简单协作
   - 多人：需要协调

5. **只是通知一下就行吗？**
   - 是：单向通知
   - 否：需要双向交流

#### 用表格快速判断

| 你的情况                 | 依赖类型 | 生活例子           |
| ------------------------ | -------- | ------------------ |
| 用户问问题，要立刻回答   | 实时同步 | 打电话问路         |
| 任务完成，更新一下知识库 | 异步通知 | 发微信说"我到了"   |
| 传递任务列表给别人       | 数据传递 | 递一张购物清单     |
| 需要记住用了哪些规则     | 关联引用 | 记下朋友的电话号码 |
| 多个部门一起完成一件事   | 流程协调 | 项目经理安排工作   |

### 第二步：选择解决模式（花30分钟）

#### 简单决策表

根据第一步的问题，这样选择：

```
问：需要立刻得到结果吗？
├── 是 → 问：需要找多个部门吗？
│   ├── 是 → 选【应用层协调】（经理模式）
│   └── 否 → 问：数据格式一样吗？
│       ├── 是 → 选【值对象传递】（递纸条）
│       └── 否 → 选【防腐层】（翻译官）
└── 否 → 问：只是通知吗？
    ├── 是 → 选【领域事件】（发短信）
    └── 否 → 问：需要记住关系吗？
        ├── 是 → 选【标识引用】（记电话）
        └── 否 → 选【领域服务协作】（找同事帮忙）
```

---

## 🔬 详细模式选择（适合复杂场景）

### 📋 模式选择决策树

```
开始
  ↓
❓ 是否需要实时响应？
  ├── ✅ 是 → ❓ 是否需要强一致性？
  │       ├── ✅ 是 → 🏗️ 应用层协调模式
  │       └── ❌ 否 → 🤝 领域服务协作模式
  └── ❌ 否 → ❓ 是否只是数据传递？
          ├── ✅ 是 → 📦 值对象传递模式
          └── ❌ 否 → ❓ 是否需要完全解耦？
                  ├── ✅ 是 → 📢 领域事件模式
                  └── ❌ 否 → 🆔 标识引用模式
```

### 📋 准备工作

#### 1. 创建接口目录结构
```bash
# 为每个领域创建interfaces目录
mkdir -p internal/modules/{domain}/interfaces

# 标准目录结构
internal/modules/order/interfaces/
├── input.go      # 需要的外部接口
├── output.go     # 对外提供的接口
└── events.go     # 领域事件定义
```

#### 2. 接口设计原则
- **单一职责**：每个接口只负责一个明确的功能
- **窄接口**：接口方法尽可能少，职责聚焦
- **依赖倒置**：依赖抽象接口，不依赖具体实现
- **业务语义**：接口命名体现业务意图，不暴露技术细节

### 🔧 接口设计方法

#### 1. 输入接口设计（当前领域需要的依赖）
**位置**：`domain/{current}/interfaces/input.go`

**设计模式**：
```go
// InventoryProvider 接口：Order领域需要Inventory的能力
type InventoryProvider interface {
    // 检查库存可用性 - 业务语义明确
    CheckAvailability(productId string, quantity int) (bool, error)

    // 预留库存 - 参数和返回值都体现业务意图
    ReserveStock(productId string, quantity int) (*Reservation, error)
}

// PaymentProcessor 接口：Order只需要发起支付，不关心支付细节
type PaymentProcessor interface {
    InitiatePayment(orderId string, amount Money) (*PaymentIntent, error)
}
```

#### 2. 输出接口设计（当前领域对外提供的服务）
**位置**：`domain/{current}/interfaces/output.go`

**设计模式**：
```go
// OrderProcessor 接口：Order领域对外提供的订单处理能力
type OrderProcessor interface {
    CreateOrder(customerId string, items []OrderItem) (*Order, error)
    CancelOrder(orderId string) error
}

// OrderQueryService 接口：Order领域提供的查询能力
type OrderQueryService interface {
    GetOrderById(orderId string) (*Order, error)
    GetOrdersByCustomer(customerId string) ([]Order, error)
}
```

#### 3. 事件接口设计（领域事件发布和订阅）
**位置**：`domain/{current}/interfaces/events.go`

**设计模式**：
```go
// PlanGenerated 事件：计划生成事件
type PlanGenerated struct {
    EventID    string
    PlanID     string
    TODOTree   *TODOTree
    Timestamp  time.Time
}

func (e OrderCreated) EventName() string { return "order.created" }

// EventPublisher 接口：事件发布能力
type EventPublisher interface {
    Publish(event interface{}) error
}

// EventSubscriber 接口：事件订阅能力
type EventSubscriber interface {
    Subscribe(eventType interface{}, handler interface{}) error
}
```

### ✅ 验收标准
- [ ] 每个领域都有完整的interfaces目录
- [ ] 输入接口清晰定义了需要的外部依赖
- [ ] 输出接口明确定义了提供的服务能力
- [ ] 事件接口定义了领域事件和发布订阅机制
- [ ] 所有接口都有清晰的业务语义和注释
- [ ] 接口通过编译检查，无语法错误

### 📄 输出文档
更新 `docs/ddd.md` 第6部分（依赖分析），添加接口设计章节：

```markdown
## 接口契约设计

### Order领域
#### 输入接口（需要的依赖）
- InventoryProvider：库存检查和预留
- PaymentProcessor：支付发起

#### 输出接口（提供的服务）
- OrderProcessor：订单创建和取消
- OrderQueryService：订单查询

#### 事件接口
- OrderCreated：订单创建事件
- OrderCancelled：订单取消事件

### Inventory领域
#### 输入接口
- [无主要依赖]

#### 输出接口
- InventoryManager：库存管理和查询
- StockValidator：库存验证

#### 事件接口
- StockReserved：库存预留事件
- StockReleased：库存释放事件
```

### 🛠️ 实施指南

#### 步骤1：分析依赖需求
```go
// 分析Order领域需要什么
type OrderService struct {
    // 当前直接依赖 - 需要抽象为接口
    inventorySvc *inventory.Service
    paymentSvc *payment.Service
}

// 转换为接口依赖
type OrderService struct {
    inventoryProvider InventoryProvider     // 接口依赖
    paymentProcessor PaymentProcessor       // 接口依赖
}
```

#### 步骤2：定义接口契约
```go
// domain/order/interfaces/input.go
package order

// InventoryProvider 定义Order需要Inventory的能力
type InventoryProvider interface {
    // CheckAvailability 检查商品库存是否充足
    // productId: 商品ID
    // quantity: 需要的数量
    // 返回: 是否可用，error
    CheckAvailability(productId string, quantity int) (bool, error)

    // ReserveStock 预留商品库存
    // productId: 商品ID
    // quantity: 预留的数量
    // 返回: 预留信息，error
    ReserveStock(productId string, quantity int) (*Reservation, error)
}
```

#### 步骤3：创建适配器
```go
// infrastructure/adapters/inventory_adapter.go
package adapters

// InventoryAdapter 适配器：将外部库存服务适配为订单需要的接口
// 电商系统示例：将外部库存服务适配为订单需要的接口
type InventoryAdapter struct {
    inventorySvc *inventory.Service
}

func (a *InventoryAdapter) CheckAvailability(productId string, quantity int) (bool, error) {
    // 调用外部库存服务
    stock, err := a.inventorySvc.GetStock(productId)
    if err != nil {
        return false, err
    }

    // 转换数据格式（防腐层作用）
    return stock.AvailableQuantity >= quantity, nil
}
```

### ⚠️ 常见问题
- **接口过宽**：一个接口承担太多职责，拆分为多个专用接口
- **接口命名技术化**：使用业务语义命名，如RuleProvider而非IRuleService
- **缺少错误处理**：接口方法要有明确的错误返回
- **循环依赖**：接口定义在客户端领域，避免服务端依赖客户端

---

## 🎯 第三步：接口契约设计（Day 3，2-3小时）

### 🎯 目标
基于选择的依赖模式，实现具体的接口契约和适配器。

### 📋 核心关系：接口是模式的实现手段

每一种解依赖模式，都需要通过接口（Interface）来达成。接口定义了领域之间的契约，而模式决定了如何使用这些契约。

**核心原则**：模式决定接口的设计方式（防腐层需要适配器，事件模式需要发布订阅），接口是实现模式的工具。

### 📋 模式与接口的对应关系

#### 1. 🏗️ 应用层协调模式 ↔ 协调器接口
**模式要点**：应用层服务协调多个领域服务，完成用例。  
**接口作用**：应用层依赖各个领域服务的接口，而不是具体实现。

```go
// 应用层服务：依赖多个领域服务的接口
type OrderPlacementOrchestrator struct {
    orderService     order.Service      // 接口
    inventoryService inventory.Service  // 接口
    paymentService   payment.Service    // 接口
}
```

#### 2. 🛡️ 防腐层模式 ↔ 适配器接口
**模式要点**：在两个领域之间建立翻译层，防止领域模型相互污染。  
**接口作用**：防腐层本身就是一个接口，定义了如何将外部模型转换为内部模型。

```go
// 在Order领域定义防腐层接口
type InventoryAdapter interface {
    // 将外部库存信息转换为订单领域的格式
    CheckStockAvailability(productId string, quantity int) (bool, error)
}

// 在基础设施层实现这个接口
type InventoryAdapterImpl struct {
    inventoryClient inventory.Client  // 外部库存服务的客户端
}
```

#### 3. 📦 值对象传递模式 ↔ 值对象定义
**模式要点**：通过不可变的值对象在领域间传递数据。  
**接口作用**：值对象本身不需要接口，但传递值对象的方法需要接口。

```go
// 值对象本身是具体类型，但传递它的服务使用接口
type OrderTotalCalculator interface {
    Calculate(items []OrderItem, discount Discount) (Money, error)  // 返回一个值对象
}
```

#### 4. 📢 领域事件模式 ↔ 事件接口
**模式要点**：通过事件进行异步通信，解耦领域。  
**接口作用**：事件发布者和订阅者通过事件接口（事件定义）进行通信。

```go
// 事件定义（共享契约）
type PlanGeneratedEvent struct {
    PlanID    string
    TODOTree  *TODOTree
    Timestamp time.Time
}

// 事件处理器接口
type EventHandler interface {
    Handle(event interface{}) error
}
```

#### 5. 🆔 标识引用模式 ↔ 仓储接口
**模式要点**：通过ID引用其他聚合，需要时再加载。  
**接口作用**：通过仓储接口按ID加载聚合。

```go
// 仓储接口
type PlanRepository interface {
    FindByID(id string) (*Plan, error)
    Save(plan *Plan) error
}

// 在需要时通过ID加载
func (s *GraphService) ExecutePlan(planID string) error {
    plan, err := s.planRepo.FindByID(planID)  // 通过接口加载
    // 使用plan...
}
```

#### 6. 🤝 领域服务协作模式 ↔ 服务接口
**模式要点**：一个领域服务直接调用另一个领域服务。  
**接口作用**：被调用的领域服务通过接口暴露能力。

```go
// Inventory领域提供的服务接口
type InventoryProvider interface {
    CheckAvailability(productId string, quantity int) (bool, error)
}

// Order服务依赖这个接口
type OrderService struct {
    inventoryProvider InventoryProvider
}
```

### 🏆 接口设计最佳实践

#### 1. 🔄 接口定义在调用方（依赖倒置原则）
**好处**：调用方定义它需要什么，而不是提供方定义提供什么。

```go
// Order服务需要Inventory的库存信息，在Order领域定义接口
package order

type InventoryProvider interface {
    GetRulesForGoal(goal string) ([]Rule, error)
}
// 由Inventory领域实现这个接口
```

#### 2. 🎯 保持接口小巧（接口隔离原则）
**好处**：避免接口臃肿，减少不必要的依赖。

```go
// 按职责拆分接口，而不是一个大而全的接口
type RuleFinder interface {
    FindRules(goal string) ([]Rule, error)
}

type RuleManager interface {
    SaveRule(rule Rule) error
    UpdateRule(id string, rule Rule) error
}
```

#### 3. 💬 接口命名反映业务能力
**好处**：代码更符合领域语言，易于理解。

```go
// ✅ 业务语义命名
type RuleProvider interface { ... }

// ❌ 技术命名
type IInventoryService interface { ... }
```

#### 4. 🧪 为接口编写测试替身
**好处**：便于单元测试，可以模拟依赖。

```go
// 测试中使用Mock实现
type MockRuleProvider struct {
    GetRulesForGoalFunc func(goal string) ([]Rule, error)
}

func (m *MockRuleProvider) GetRulesForGoal(goal string) ([]Rule, error) {
    return m.GetRulesForGoalFunc(goal)
}
```

### 📋 模式与接口对应关系速查表

| 模式         | 接口的角色         | 生活比喻                     |
| ------------ | ------------------ | ---------------------------- |
| 应用层协调   | 指挥官的通讯录     | 项目经理通过通讯录找人       |
| 防腐层       | 翻译的工作合同     | 翻译按照合同要求翻译         |
| 值对象传递   | 快递单上的收件信息 | 快递员只看地址，不问你是谁   |
| 领域事件     | 报纸订阅协议       | 报社按协议发报，读者按需收报 |
| 标识引用     | 联系人列表         | 你存电话号码，需要时才打     |
| 领域服务协作 | 同事间的分工协议   | A同事按协议找B同事帮忙       |

**总结**：模式是"思路"，接口是"工具"。模式告诉你该怎么做，接口帮你实现它。

### 🛠️ 实施步骤

#### 步骤1：创建接口目录结构
```bash
# 为每个领域创建interfaces目录
mkdir -p internal/modules/{domain}/interfaces

# 标准目录结构
internal/modules/order/interfaces/
├── input.go      # 需要的外部接口
├── output.go     # 对外提供的接口
└── events.go     # 领域事件定义
```

#### 步骤2：输入接口设计（当前领域需要的依赖）
**位置**：`domain/{current}/interfaces/input.go`

**设计模式**：
```go
// InventoryProvider 接口：Order领域需要Inventory的能力
type InventoryProvider interface {
    // 检查库存可用性 - 业务语义明确
    CheckAvailability(productId string, quantity int) (bool, error)

    // 预留库存 - 参数和返回值都体现业务意图
    ReserveStock(productId string, quantity int) (*Reservation, error)
}

// PaymentProcessor 接口：Order只需要发起支付，不关心支付细节
type PaymentProcessor interface {
    InitiatePayment(orderId string, amount Money) (*PaymentIntent, error)
}
```

#### 步骤3：输出接口设计（当前领域对外提供的服务）
**位置**：`domain/{current}/interfaces/output.go`

**设计模式**：
```go
// OrderProcessor 接口：Order领域对外提供的订单处理能力
type OrderProcessor interface {
    CreateOrder(customerId string, items []OrderItem) (*Order, error)
    CancelOrder(orderId string) error
}

// OrderQueryService 接口：Order领域提供的查询能力
type OrderQueryService interface {
    GetOrderById(orderId string) (*Order, error)
    GetOrdersByCustomer(customerId string) ([]Order, error)
}
```

#### 步骤4：事件接口设计（领域事件发布和订阅）
**位置**：`domain/{current}/interfaces/events.go`

**设计模式**：
```go
// OrderCreated 事件：订单创建事件
type OrderCreated struct {
    EventID    string
    OrderID    string
    UserID     string
    Items      []OrderItem
    Timestamp  time.Time
}

func (e OrderCreated) EventName() string { return "order.created" }

// EventPublisher 接口：事件发布能力
type EventPublisher interface {
    Publish(event interface{}) error
}

// EventSubscriber 接口：事件订阅能力
type EventSubscriber interface {
    Subscribe(eventType interface{}, handler interface{}) error
}
```

#### 步骤5：实现适配器（如果需要）
```go
// 防腐层适配器实现
// infrastructure/adapters/inventory_adapter.go
package adapters

type InventoryAdapter struct {
    inventorySvc *inventory.Service
}

func (a *InventoryAdapter) CheckAvailability(productId string, quantity int) (bool, error) {
    // 调用外部库存服务
    stock, err := a.inventorySvc.GetStock(productId)
    if err != nil {
        return false, err
    }

    // 转换数据格式（防腐层作用）
    return stock.AvailableQuantity >= quantity, nil
}
```

### 📋 模式选择与接口设计的决策流程

**工作流**：场景识别 → 模式选择 → 接口设计 → 实现验证

1. **识别依赖场景**：通过5个简单问题快速判断依赖类型
2. **选择解依赖模式**：根据场景选择合适的DDD模式
3. **设计对应的接口**：根据选择的模式设计具体的接口契约
4. **实现验证**：验证接口设计是否符合模式要求

### ✅ 验收标准
- [ ] 每个领域都有完整的interfaces目录
- [ ] 输入接口清晰定义了需要的外部依赖
- [ ] 输出接口明确定义了提供的服务能力
- [ ] 事件接口定义了领域事件和发布订阅机制（如适用）
- [ ] 每个选择的模式都有对应的接口实现
- [ ] 接口契约符合模式要求
- [ ] 适配器正确实现了防腐层功能（如适用）
- [ ] 所有接口都有清晰的业务语义和注释
- [ ] 接口通过编译检查，无语法错误

### 📋 快速参考表

| 场景                | 推荐模式     | 接口设计要点               |
| ------------------- | ------------ | -------------------------- |
| 实时响应+强一致性   | 应用层协调   | 协调器接口调用多个领域服务 |
| 实时响应+最终一致性 | 领域服务协作 | 窄接口直接调用             |
| 数据格式不匹配      | 防腐层       | 适配器接口转换模型         |
| 只需要数据传递      | 值对象传递   | 不可变值对象               |
| 完全异步解耦        | 领域事件     | 事件发布订阅接口           |
| 需要按需加载        | 标识引用     | 仓储接口按ID查询           |

---

## 🎯 第四步：依赖注入实现（Day 4，2-3小时）

### 🎯 目标
实现依赖注入配置，将所有依赖关系通过DI容器管理，实现松耦合。

### 📋 准备工作

#### 1. 选择DI框架
推荐使用 `samber/do`：
```go
go get github.com/samber/do@v1
```

#### 2. 创建DI配置结构
```bash
# 创建依赖注入目录
mkdir -p internal/infrastructure/di

# 标准文件结构
internal/infrastructure/di/
├── container.go     # 容器构建
├── providers.go     # 服务提供者
├── config.go        # 配置管理
└── types.go         # 类型定义
```

### 🔧 DI实现方法

#### 1. 定义服务接口
```go
// internal/infrastructure/di/types.go
package di

import (
    "context"
    // 导入所有领域接口
    "your-project/internal/modules/order/interfaces"
    "your-project/internal/modules/inventory/interfaces"
    "your-project/internal/modules/customer/interfaces"
)

// ServiceContainer 服务容器接口
type ServiceContainer interface {
    // 领域服务
    OrderService() order.OrderProcessor
    InventoryService() inventory.StockProvider
    CustomerService() customer.CustomerProvider

    // 基础设施服务
    Database() *sql.DB
    EventBus() events.Bus
    Logger() logging.Logger

    // 适配器
    InventoryAdapter() order.InventoryProvider
}
```

#### 2. 实现服务提供者
```go
// internal/infrastructure/di/providers.go
package di

import (
    "database/sql"
    "your-project/internal/infrastructure/adapters"
    "your-project/internal/infrastructure/database"
    "your-project/internal/infrastructure/events"
    "your-project/internal/infrastructure/logging"
    "your-project/internal/modules/knowledge/infrastructure"
    "your-project/internal/modules/planning/infrastructure"
    "your-project/internal/modules/execution/infrastructure"

    "github.com/samber/do"
)

// ProvideDatabase 提供数据库连接
func ProvideDatabase(i *do.Injector) (*sql.DB, error) {
    config := do.MustInvoke[Config](i)
    return database.NewConnection(config.Database)
}

// ProvideEventBus 提供事件总线
func ProvideEventBus(i *do.Injector) (events.Bus, error) {
    config := do.MustInvoke[Config](i)
    return events.NewRedisBus(config.Redis)
}

// ProvideLogger 提供日志记录器
func ProvideLogger(i *do.Injector) (logging.Logger, error) {
    config := do.MustInvoke[Config](i)
    return logging.NewZapLogger(config.Log)
}

// ProvideInventoryService 提供库存服务
func ProvideInventoryService(i *do.Injector) (inventory.StockProvider, error) {
    db := do.MustInvoke[*sql.DB](i)
    return infrastructure.NewInventoryService(db)
}

// ProvideInventoryAdapter 提供库存适配器
func ProvideInventoryAdapter(i *do.Injector) (order.InventoryProvider, error) {
    inventorySvc := do.MustInvoke[inventory.StockProvider](i)
    return adapters.NewInventoryAdapter(inventorySvc)
}

// ProvideOrderService 提供订单服务
func ProvideOrderService(i *do.Injector) (order.OrderProcessor, error) {
    inventoryAdapter := do.MustInvoke[order.InventoryProvider](i)
    eventBus := do.MustInvoke[events.Bus](i)
    logger := do.MustInvoke[logging.Logger](i)

    return infrastructure.NewOrderService(
        inventoryAdapter,
        eventBus,
        logger,
    )
}

// ProvideCustomerService 提供客户服务
func ProvideCustomerService(i *do.Injector) (customer.CustomerProvider, error) {
    db := do.MustInvoke[*sql.DB](i)
    logger := do.MustInvoke[logging.Logger](i)

    return infrastructure.NewCustomerService(db, logger)
}
```

#### 3. 构建DI容器
```go
// internal/infrastructure/di/container.go
package di

import (
    "github.com/samber/do"
)

// Container 依赖注入容器
type Container struct {
    *do.Injector
}

// NewContainer 创建新的DI容器
func NewContainer(config Config) (*Container, error) {
    injector := do.New()

    // 注册配置
    do.ProvideValue(injector, config)

    // 注册基础设施服务
    do.Provide(injector, ProvideDatabase)
    do.Provide(injector, ProvideEventBus)
    do.Provide(injector, ProvideLogger)

    // 注册领域服务
    do.Provide(injector, ProvideKnowledgeService)
    do.Provide(injector, ProvideInventoryAdapter)
    do.Provide(injector, ProvideOrderService)
    do.Provide(injector, ProvideCustomerService)

    return &Container{Injector: injector}, nil
}

// GetOrderService 获取订单服务
func (c *Container) OrderService() order.OrderProcessor {
    return do.MustInvoke[order.OrderProcessor](c.Injector)
}

// GetInventoryService 获取库存服务
func (c *Container) InventoryService() inventory.StockProvider {
    return do.MustInvoke[inventory.StockProvider](c.Injector)
}

// GetCustomerService 获取客户服务
func (c *Container) CustomerService() customer.CustomerProvider {
    return do.MustInvoke[customer.CustomerProvider](c.Injector)
}
```

#### 4. 配置管理
```go
// internal/infrastructure/di/config.go
package di

import (
    "github.com/caarlos0/env/v10"
)

// Config 应用配置
type Config struct {
    Database DatabaseConfig `env:"DATABASE"`
    Redis    RedisConfig    `env:"REDIS"`
    Log      LogConfig      `env:"LOG"`
}

// DatabaseConfig 数据库配置
type DatabaseConfig struct {
    Host     string `env:"HOST" envDefault:"localhost"`
    Port     int    `env:"PORT" envDefault:"5432"`
    User     string `env:"USER" envDefault:"postgres"`
    Password string `env:"PASSWORD,required"`
    Database string `env:"DATABASE,required"`
}

// RedisConfig Redis配置
type RedisConfig struct {
    Host     string `env:"HOST" envDefault:"localhost"`
    Port     int    `env:"PORT" envDefault:"6379"`
    Password string `env:"PASSWORD"`
}

// LogConfig 日志配置
type LogConfig struct {
    Level  string `env:"LEVEL" envDefault:"info"`
    Format string `env:"FORMAT" envDefault:"json"`
}

// LoadConfig 从环境变量加载配置
func LoadConfig() (Config, error) {
    var config Config
    if err := env.Parse(&config); err != nil {
        return config, err
    }
    return config, nil
}
```

### ✅ 验收标准
- [ ] DI容器能够正常构建所有服务
- [ ] 所有依赖关系通过接口注入
- [ ] 服务实例化无循环依赖
- [ ] 配置加载正确，支持环境变量
- [ ] 容器提供类型安全的服务访问方法

### 📄 输出文档
写入 `docs/ddd.md` 第6部分（DI 实现指南）：

```markdown
# 依赖注入实现指南

## 容器架构
```mermaid
graph TD
    A[Container] --> B[基础设施层]
    A --> C[领域层]
    A --> D[适配器层]

    B --> B1[Database]
    B --> B2[EventBus]
    B --> B3[Logger]

    C --> C1[OrderService]
    C --> C2[InventoryService]
    C --> C3[CustomerService]

    D --> D1[InventoryAdapter]
```

## 服务依赖关系
- OrderService → InventoryAdapter, EventBus, Logger
- InventoryAdapter → InventoryService
- CustomerService → EventBus, Logger

## 配置管理
- 支持环境变量配置
- 提供默认值
- 验证必需配置项

## 使用示例
```go
// 创建容器
config, _ := di.LoadConfig()
container, _ := di.NewContainer(config)

// 获取服务
orderSvc := container.OrderService()
inventorySvc := container.InventoryService()

// 使用服务
order, err := orderSvc.PlaceOrder("customer-123", items, context)
```
```

### 🛠️ 实施指南

#### 步骤1：基础设施服务注册
从底层基础设施开始注册，确保依赖链的正确顺序。

#### 步骤2：领域服务注册
按照依赖顺序注册领域服务，先注册被依赖的服务，再注册依赖其他服务的服务。

#### 步骤3：适配器注册
注册防腐层适配器，确保接口适配正确。

#### 步骤4：测试DI配置
编写测试验证容器能够正确构建所有服务。

### ⚠️ 常见问题
- **循环依赖**：检查服务依赖关系，避免A依赖B，B又依赖A
- **接口不匹配**：确保适配器实现了正确的接口
- **配置错误**：验证环境变量名称和默认值设置
- **服务初始化失败**：检查数据库连接和外部服务可用性

---



## 🎯 第七步：持续优化（Day 7，1-2小时）

### 🎯 目标
建立持续优化机制，确保依赖管理效果长期保持。

### 📋 优化流程

#### 1. 定期依赖审查
```markdown
# 依赖审查清单（每周执行）

## 1. 依赖合理性审查
- [ ] 每个依赖是否都有明确的业务理由？
- [ ] 是否有循环依赖？
- [ ] 依赖方向是否符合稳定抽象原则？

## 2. 模式适用性审查
- [ ] 当前模式是否仍然合适？
- [ ] 是否有性能瓶颈？
- [ ] 是否有更好的模式可用？

## 3. 接口质量审查
- [ ] 接口是否保持窄而专一？
- [ ] 接口契约是否清晰？
- [ ] 是否有接口膨胀的趋势？

## 4. 监控数据审查
- [ ] 依赖调用成功率是否达标？
- [ ] 延迟是否在可接受范围？
- [ ] 错误类型是否合理？

## 5. 测试覆盖审查
- [ ] 依赖相关的测试是否充分？
- [ ] 集成测试是否覆盖主要场景？
- [ ] 是否有测试难以编写的问题？
```

#### 2. 重构工作流
```
发现依赖问题 → 分析影响范围 → 设计解决方案 → 编写测试 → 实施重构 → 验证效果
```

#### 3. 性能优化
- 识别性能瓶颈
- 优化慢依赖调用
- 实现缓存策略
- 调整并发策略

### 📈 效果评估

#### 成功标准检查表
```markdown
# 依赖管理成功标准

## 架构层面
- [ ] 没有编译时循环依赖
- [ ] 每个领域可以独立测试
- [ ] 领域边界清晰
- [ ] 依赖方向稳定

## 代码质量
- [ ] 接口窄而专一
- [ ] 依赖通过接口而不是实现
- [ ] 错误处理得当
- [ ] 测试覆盖充分

## 运行时表现
- [ ] 依赖调用成功率 >99.9%
- [ ] 平均延迟在可接受范围
- [ ] 错误有清晰的监控
- [ ] 系统可观测性强

## 团队协作
- [ ] 团队理解依赖模式
- [ ] 代码评审能发现依赖问题
- [ ] 重构流程清晰
- [ ] 文档完善可用
```

### 🎉 完成庆祝
恭喜你完成了DDD领域依赖管理的8天实战！这是一项重要的架构改进工作。

**主要收获**：
- 掌握了依赖识别和分类的方法
- 学会了5种DDD依赖模式的选择和应用
- 实现了基于模式的接口契约设计
- 建立了依赖注入配置
- 建立了测试和监控体系

**后续工作**：
- 定期执行依赖审查
- 持续监控系统表现
- 根据业务变化调整依赖关系
- 分享经验给团队其他成员

---

## 📚 参考资料

### 推荐阅读
- [DDD Reference](https://domainlanguage.com/ddd/reference/)
- [Implementing Domain-Driven Design](https://www.amazon.com/Implementing-Domain-Driven-Design-Vaughn-Vernon/dp/0321834577)
- [Clean Architecture](https://www.amazon.com/Clean-Architecture-Craftsmans-Software-Structure/dp/0134494164)

### 工具资源
- [samber/do](https://github.com/samber/do) - 依赖注入框架
- [prometheus](https://prometheus.io/) - 监控系统
- [jaeger](https://www.jaegertracing.io/) - 分布式追踪

记住：良好的依赖管理不是一次性工作，而是持续的实践。定期回顾和优化，才能构建出健壮、可维护的系统。
```

### 📋 实施指南

#### 1. 分阶段执行
- **Day 1**：依赖识别与分类
- **Day 2**：依赖模式选择
- **Day 3**：基于模式的接口契约设计
- **Day 4**：依赖注入实现
- **Day 5**：测试策略制定
- **Day 6**：监控和可观测性
- **Day 7**：持续优化
- **Day 8**：总结和验收

#### 2. 风险控制
- 每天结束时进行代码审查
- 关键修改前编写测试
- 准备回滚方案
- 监控系统稳定性

#### 3. 团队协作
- 每日站会同步进度
- 每周代码审查会议
- 文档共享和知识传递

### 🎯 预期收益

**短期收益（1-2周）**：
- 减少编译时依赖错误
- 提高单元测试编写效率
- 明确服务职责边界

**中期收益（1-3个月）**：
- 降低功能开发时的耦合问题
- 提高系统可维护性
- 减少重构时的影响范围

**长期收益（3-6个月）**：
- 建立可持续的架构演进机制
- 提升团队的DDD实践能力
- 为微服务拆分奠定基础

---

## 🏆 成功标志

当你看到以下迹象时，说明依赖管理优化成功：

1. **代码编译**：没有循环依赖编译错误
2. **测试执行**：单元测试可以独立运行，不需要完整环境
3. **功能开发**：新功能开发时只需要修改相关领域，不需要了解全局依赖
4. **问题定位**：当出现问题时，可以快速定位到具体领域和依赖关系
5. **重构安全**：重构一个领域时，其他领域不受影响
6. **性能监控**：可以通过监控指标识别性能瓶颈
7. **团队效率**：新成员可以快速理解系统架构和依赖关系

这个优化后的文档现在更加结构化、实用性强，包含了具体的实施步骤、代码示例、验收标准和常见问题解答，应该更容易让读者实践DDD领域依赖管理。文档从原来的413行增加到更详细的内容，但保持了清晰的逻辑结构和可操作性。
第二步：设计领域接口契约（2-3小时）
实践：创建接口契约文档
go
// contracts/order_interfaces.md
# Order领域对外的接口需求

## 需要的依赖（Order依赖别人）

### 1. 库存检查接口
```go
// 在domain/order/interfaces/input.go
type InventoryProvider interface {
    // 检查库存可用性
    CheckAvailability(productId string, quantity int) (bool, error)

    // 预留库存
    ReserveStock(productId string, quantity int) (*Reservation, error)

    // 窄接口：只暴露需要的方法
}
2. 支付发起接口
go
type PaymentProcessor interface {
    InitiatePayment(orderId string, amount Money) (*PaymentIntent, error)
    // 只需要发起支付，不关心支付细节
}
提供的接口（别人依赖Order）
1. 订单处理接口
go
// 在domain/order/interfaces/output.go
type OrderProcessor interface {
    CreateOrder(customerId string, items []OrderItem) (*Order, error)
    CancelOrder(orderId string) error
}
2. 订单查询接口
go
type OrderQueryService interface {
    GetOrderById(orderId string) (*Order, error)
    GetOrdersByCustomer(customerId string) ([]Order, error)
}
实践步骤：

为每个领域创建interfaces/目录

编写input.go（需要的外部接口）和output.go（对外提供的接口）

保持接口窄而专一

为每个接口编写注释，说明使用场景

第三步：选择并应用模式（3-4小时）
模式选择决策树实施
text
对于每个依赖，按照这个流程图选择模式：

开始
  ↓
问：是否需要实时响应？
  ├── 是 → 问：是否需要强一致性？
  │       ├── 是 → 选择：应用层协调模式
  │       └── 否 → 选择：领域服务协作模式
  └── 否 → 问：是否只是数据传递？
          ├── 是 → 选择：值对象传递模式
          └── 否 → 问：是否需要完全解耦？
                  ├── 是 → 选择：领域事件模式  
                  └── 否 → 选择：标识引用模式
模式实施模板
模板1：应用层协调模式实现
go
// 1. 创建应用层服务
type OrderPlacementOrchestrator struct {
    customerService customer.Service
    inventoryService inventory.Service
    pricingService   pricing.Service
    paymentService   payment.Service
}

// 2. 实现协调逻辑
func (o *OrderPlacementOrchestrator) PlaceOrder(
    customerId string,
    items []OrderItem,
) (*Order, error) {
    // 步骤清晰，调用顺序明确
    // 1. 验证客户
    customer := o.customerService.GetById(customerId)

    // 2. 检查库存
    for _, item := range items {
        o.inventoryService.CheckAvailability(item.ProductId, item.Quantity)
    }

    // 3. 计算价格
    total := o.pricingService.CalculateTotal(items)

    // 4. 发起支付
    payment := o.paymentService.InitiatePayment(customerId, total)

    // 5. 创建订单
    order := NewOrder(customerId, items, total, payment.Id)

    return order, nil
}

// 3. 错误处理和回滚策略
func (o *ComplexTaskOrchestrator) handleWithRollback() {
    // 记录每个步骤的状态
    // 失败时可以回滚或补偿
}
模板2：防腐层模式实现
go
// 1. 定义适配器接口（在消费者领域）
// domain/planning/adapters/knowledge_adapter.go
package order

type InventoryAdapter interface {
    // 转换外部库存为订单可用的格式
    CheckAvailability(productId string, quantity int) (bool, error)
    ReserveStock(productId string, quantity int) (*Reservation, error)
}

// 2. 实现适配器（可以放在基础设施层）
// infrastructure/adapters/inventory_adapter.go
package adapters

type InventoryAdapter struct {
    inventoryService *inventory.Service
    transformer      *InventoryTransformer
}

func (a *InventoryAdapter) CheckAvailability(
    productId string,
    quantity int,
) (bool, error) {
    // 调用库存服务
    stock, err := a.inventoryService.GetStock(productId)
    if err != nil {
        return false, err
    }

    // 转换模型
    return stock.AvailableQuantity >= quantity, nil
}

// 3. 注入使用
type PlanningService struct {
    inventoryAdapter InventoryAdapter  // 而不是直接依赖inventory.Service
}
模板3：领域事件模式实现
go
// 1. 定义事件
// domain/shared/events/plan_generated.go
package events

type PlanGeneratedEvent struct {
    EventID    string
    PlanID     string
    TODOTree   *planning.TODOTree
    Timestamp  time.Time
}

func (e PlanGeneratedEvent) Name() string { return "plan.generated" }

// 2. 发布事件
func (s *PlanningService) GeneratePlan(goal string) (*Plan, error) {
    plan := createPlan(goal)
    
    // 发布事件
    event := events.PlanGeneratedEvent{
        EventID:   uuid.New().String(),
        PlanID:    plan.ID,
        TODOTree:  plan.TODOTree,
        Timestamp: time.Now(),
    }
    
    s.eventPublisher.Publish(event)
    
    return plan, nil
}

// 3. 订阅事件（在其他领域）
func (s *GraphService) RegisterEventHandlers() {
    s.eventBus.Subscribe(
        events.PlanGeneratedEvent{},
        s.handlePlanGenerated,
    )
}

func (s *GraphService) handlePlanGenerated(event events.PlanGeneratedEvent) {
    // 异步处理
    go func() {
        graph, err := s.BuildGraph(event.TODOTree)
        if err != nil {
            s.logger.Error("构建图失败", err)
            return
        }
        s.ExecuteGraph(graph)
    }()
}
第四步：实现依赖注入配置（2-3小时）
实践：创建依赖注入配置文件
go
// infrastructure/di/container.go
package di

import (
    "agent/application"
    "agent/conversation"
    "agent/planning"
    "agent/knowledge"
    "agent/execution"
    "agent/infrastructure/adapters"
)

// BuildContainer 组装所有依赖
func BuildContainer() (*Container, error) {
    // 1. 基础设施层
    db := initDatabase()
    eventBus := messaging.NewEventBus()
    logger := observability.NewLogger()
    
    // 2. 领域服务实现
    knowledgeService := knowledge.NewService(db)
    conversationService := conversation.NewService()
    
    // 3. 适配器（防腐层）
    knowledgeAdapter := adapters.NewKnowledgeToPlanningAdapter(knowledgeService)
    
    // 4. 领域服务（注入依赖）
    planningService := planning.NewService(
        knowledgeAdapter,  // 通过适配器获取知识
        eventBus,
        logger,
    )
    
    executionService := execution.NewService(
        eventBus,
        logger,
    )
    
    // 5. 应用层服务
    agentService := application.NewAgentService(
        conversationService,
        planningService,
        executionService,
        eventBus,
    )
    
    return &Container{
        AgentService: agentService,
        // ... 其他服务
    }, nil
}

// 配置管理
type Config struct {
    Dependencies map[string]DependencyConfig `yaml:"dependencies"`
}

type DependencyConfig struct {
    Mode      string `yaml:"mode"`  // "sync", "async", "event"
    Timeout   string `yaml:"timeout"`
    Retries   int    `yaml:"retries"`
}
依赖配置表
yaml
# config/dependencies.yaml
dependencies:
  planning.knowledge:
    mode: "sync"          # 同步调用
    adapter: "knowledge_adapter"
    timeout: "5s"
    retries: 3
    
  execution.planning:
    mode: "event"         # 事件驱动
    event: "task_completed"
    queue: "execution_results"
    
  agent.conversation:
    mode: "sync"
    timeout: "2s"
    
  graph.planning:
    mode: "value_object"  # 值对象传递
    transformer: "todo_tree_to_graph"
第七步：持续优化和重构（每周1-2小时）
实践：定期依赖审查
markdown
# 依赖审查清单（每周执行）

## 1. 依赖合理性审查
- [ ] 每个依赖是否都有明确的业务理由？
- [ ] 是否有循环依赖？
- [ ] 依赖方向是否符合稳定抽象原则？

## 2. 模式适用性审查  
- [ ] 当前模式是否仍然合适？
- [ ] 是否有性能瓶颈？
- [ ] 是否有更好的模式可用？

## 3. 接口质量审查
- [ ] 接口是否保持窄而专一？
- [ ] 接口契约是否清晰？
- [ ] 是否有接口膨胀的趋势？

## 4. 监控数据审查
- [ ] 依赖调用成功率是否达标？
- [ ] 延迟是否在可接受范围？
- [ ] 错误类型是否合理？

## 5. 测试覆盖审查
- [ ] 依赖相关的测试是否充分？
- [ ] 集成测试是否覆盖主要场景？
- [ ] 是否有测试难以编写的问题？
重构工作流
text
发现依赖问题 → 分析影响范围 → 设计解决方案 → 编写测试 → 实施重构 → 验证效果

每周五下午2-4点：依赖重构时间
速查表：模式对照表
问题症状	可能的问题	推荐解决方案	实施时间
编译时循环依赖	直接相互引用	改为标识引用或事件	2-4小时
测试难以编写	强耦合	引入接口和依赖注入	3-5小时
领域模型互相污染	模型转换复杂	引入防腐层	4-6小时
性能瓶颈	同步调用链太长	改为异步事件	4-8小时
错误传播复杂	错误处理耦合	应用层统一处理	2-3小时
7天实施计划
text
第1天：依赖分析和设计
  - 绘制依赖关系图
  - 分类依赖类型
  - 选择模式
  
第2天：接口和契约
  - 定义领域接口
  - 编写接口文档
  - 创建契约测试
  
第3天：模式实现
  - 实现应用层协调
  - 实现防腐层
  - 实现事件驱动
  
第4天：依赖注入
  - 配置依赖注入
  - 编写工厂方法
  - 验证依赖解析
  
第5天：测试编写
  - 编写单元测试
  - 编写集成测试
  - 编写端到端测试
  
第6天：监控和调试
  - 添加监控
  - 添加日志
  - 添加健康检查
  
第7天：审查和优化
  - 进行依赖审查
  - 优化性能
  - 文档整理
成功标准检查表
markdown
# 依赖管理成功标准

## 架构层面
- [ ] 没有编译时循环依赖
- [ ] 每个领域可以独立测试
- [ ] 领域边界清晰
- [ ] 依赖方向稳定

## 代码质量
- [ ] 接口窄而专一
- [ ] 依赖通过接口而不是实现
- [ ] 错误处理得当
- [ ] 测试覆盖充分

## 运行时表现  
- [ ] 依赖调用成功率 >99.9%
- [ ] 平均延迟在可接受范围
- [ ] 错误有清晰的监控
- [ ] 系统可观测性强

## 团队协作
- [ ] 团队理解依赖模式
- [ ] 代码评审能发现依赖问题
- [ ] 重构流程清晰
- [ ] 文档完善可用
记住：良好的依赖管理不是一次性工作，而是持续的实践。定期回顾和优化，才能构建出健壮、可维护的系统。