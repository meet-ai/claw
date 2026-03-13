---
alwaysApply: false
---
# DDD 第六阶段步骤2：用例到领域层设计

## 核心目标

将用例分析结果转换为领域层设计，提炼核心业务概念与规则。领域层承载系统的核心业务逻辑，其设计决定了系统的业务表达能力和内核质量。

## 输出约定

本阶段输出写入 `docs/ddd.md` 第6部分（领域层设计）。输入从同文件第1、2、4、5部分读取。

---

## 参考文档

> 📚 **重要**：输入材料来自 `docs/ddd.md` 第1、2、4、5部分（业务目标、用例分析、目录结构、概念模型与领域元素）。第5部分是领域层设计的主要输入。

## 核心原则

- **领域层是业务核心**：包含纯业务逻辑，不依赖外部框架
- **聚合是事务边界**：聚合内的状态变化必须保持一致
- **实体有唯一标识**：通过唯一标识跟踪生命周期
- **值对象不可变**：通过属性完全定义，不可修改
- **领域服务协调聚合**：处理跨聚合或复杂业务逻辑

---

## 三步设计法

### 第一步：从用例中提取领域概念与行为

**目的**：识别构成领域模型的"原材料"

**输入**：
- 详尽的用例描述（主流程、分支流程、业务规则）
- 应用层设计文档（Command、DTO、Event）

**核心操作**：

#### 1. 标注名词
标记用例中描述业务实物的名词，这些是实体或值对象的候选。

**示例**：
- 实体候选：订单、商品、库存、用户
- 值对象候选：地址、价格、订单状态、商品数量

#### 2. 标注动词
标记改变业务状态或进行业务决策的动作，这些是领域行为的候选。

**示例**：
- 计算总价、验证库存、扣除库存、创建订单、取消订单

#### 3. 标注规则
圈出所有业务条件和约束，这些是业务规则和不变约束。

**示例**：
- "如果库存不足，则不能下单"
- "订单总金额必须大于零"
- "订单项数量必须大于0"

**产出**：
- **领域概念清单**：包含候选实体、值对象和行为的列表
- **业务规则集**：从用例中剥离出来的原始业务规则陈述

**检查清单**：
- [ ] 所有业务概念都已识别
- [ ] 所有业务行为都已标注
- [ ] 所有业务规则都已提取
- [ ] 概念清单分类清晰（实体/值对象/行为）

---

### 第二步：进行关键领域设计决策

**目的**：将"原材料"加工成严谨的领域设计

**输入**：第一步产出的领域概念清单与业务规则集

**核心决策与操作**：

#### 1. 划定聚合边界

**关键问题**：
- 哪些概念在业务上必须作为一个整体？
- 它们的状态变化必须保持一致吗？

**操作步骤**：
1. 将紧密关联的实体和值对象分组
2. 为每个组选择一个聚合根
3. 明确聚合根是外部访问该组的唯一入口

**示例**：
```
订单聚合：
- 聚合根：Order（订单）
- 内部成员：OrderItem（订单项）、ShippingAddress（配送地址值对象）
- 理由：订单和订单项必须一起创建、修改，订单项不能独立存在
```

**产出**：聚合列表，每个聚合明确其根实体和内部成员

#### 2. 区分实体与值对象

**关键问题**：
- 这个对象是通过其属性来定义，还是通过唯一标识来跟踪生命周期？

**判断标准**：
- **实体**：有唯一标识，需要跟踪生命周期，状态会变化
- **值对象**：通过属性完全定义，不可变，相同属性值就是同一个对象

**操作步骤**：
1. 为值对象设计完整的、不可变的属性集
2. 为实体明确唯一标识和核心状态属性

**示例**：
```go
// 实体：有唯一标识，状态会变化
type Order struct {
    ID          int64           // 唯一标识
    UserID      int64
    Status      OrderStatus     // 状态会变化
    TotalAmount decimal.Decimal
    Items       []OrderItem
}

// 值对象：通过属性完全定义，不可变
type Address struct {
    Province string
    City     string
    Street   string
    ZipCode  string
}

// 值对象：相等性比较
func (a Address) Equals(other Address) bool {
    return a.Province == other.Province &&
           a.City == other.City &&
           a.Street == other.Street &&
           a.ZipCode == other.ZipCode
}
```

**产出**：对清单中的每个概念完成类型标记（实体/值对象）

#### 3. 识别领域服务

**关键问题**：
- 这个行为是否自然地属于某个实体或值对象的职责？
- 如果不属于（需要协调多个聚合，或涉及复杂的外部依赖），它就是领域服务

**领域服务适用场景**：
- 需要协调多个聚合的操作
- 涉及复杂的外部依赖（如调用外部服务）
- 复杂的业务计算逻辑，不属于单一实体

**⚠️ 重要：不要滥用接口**

领域服务的设计应遵循"默认不使用接口"的原则，避免过度抽象。**大多数领域服务应该直接使用具体实现类，而不是定义接口和实现类**。只有在以下三种情况下才需要为领域服务定义接口：（1）需要支持多种实现策略（如不同的算法或评估方法）；（2）需要依赖外部系统（作为端口隔离外部变化）；（3）需要运行时替换实现（策略模式）。对于纯粹的领域逻辑、协调内部领域对象的服务，或简单的业务规则封装，应直接使用具体类实现，利用 Go 语言的隐式接口特性在测试时按需创建接口，而不是预先定义接口增加不必要的抽象层次。

**操作步骤**：
1. 将"无处安放"的重要业务操作定义为领域服务
2. 明确其输入、输出和职责
3. **优先使用具体实现类，仅在必要时定义接口**

**示例**：
```go
// ✅ 正确：直接使用具体领域服务（大多数情况）
type RiskCalculator struct {
    config *RiskConfig
}

func NewRiskCalculator(config *RiskConfig) *RiskCalculator {
    return &RiskCalculator{config: config}
}

func (c *RiskCalculator) Calculate(asset *Asset) *RiskScore {
    // 核心业务逻辑实现（纯领域逻辑，无外部依赖）
    return asset.CalculateRisk(c.config)
}

// ✅ 正确：需要多种策略时才定义接口
type RiskCalculationStrategy interface {
    Calculate(asset *Asset) (*RiskScore, error)
}

type ComplianceRiskStrategy struct {
    regulations []string
}

func (s *ComplianceRiskStrategy) Calculate(asset *Asset) (*RiskScore, error) {
    // 基于合规要求的计算逻辑
}

// ✅ 正确：需要依赖外部系统时定义接口（作为端口）
type RiskScoreProvider interface {
    GetScore(assetID string) (float64, error)
}

// ❌ 错误：为简单领域服务创建不必要的接口
type RiskCalculator interface {  // 不必要的接口
    Calculate(asset *Asset) *RiskScore
}

type SimpleRiskCalculator struct {  // 多余的实现类
    config *RiskConfig
}
```

**产出**：领域服务清单，包含职责说明和实现方式（具体类或接口）

#### 4. 明确不变约束

**关键问题**：
- 在每个聚合内部，有哪些规则是在任何情况下都必须永远为真的？

**操作步骤**：
1. 为每个聚合编写清晰的不变约束声明
2. 在聚合根的方法中验证这些约束

**示例**：
```go
// 订单聚合的不变约束
type Order struct {
    // ... 字段定义
}

// 不变约束：
// 1. 订单总金额必须 >= 0
// 2. 订单必须至少包含一个订单项
// 3. 每个订单项的数量必须 > 0
// 4. 订单总金额 = 所有订单项金额之和

func (o *Order) AddItem(item OrderItem) error {
    // 验证不变约束
    if item.Quantity <= 0 {
        return ErrInvalidItemQuantity
    }
    
    // 添加订单项
    o.Items = append(o.Items, item)
    
    // 重新计算总金额（保持约束4）
    o.recalculateTotal()
    
    return nil
}
```

**产出**：附着于每个聚合的不变约束列表

**检查清单**：
- [ ] 所有聚合边界已明确
- [ ] 实体和值对象已正确区分
- [ ] 领域服务已识别并定义接口
- [ ] 所有不变约束已明确并可在代码中验证

---

### 第三步：组织领域层目录与文件

**目的**：将设计决策转化为具体的文件与目录规划

**输入**：第二步产出的聚合列表、领域服务清单等

**核心操作**：

#### 1. 定义领域模型文件

为每个核心领域概念规划文件，描述其包含内容：

**聚合根文件** (`aggregate.go`)：
- 聚合根实体定义
- 内部实体/值对象定义（或引用）
- 核心业务方法签名
- 不变约束验证逻辑
- 工厂方法（如适用）

**值对象文件** (`value_object.go`)：
- 值对象属性构成
- 相等性比较逻辑
- 相关验证方法
- 不可变性保证

**领域服务接口文件** (`service.go`)：
- 领域服务接口定义
- 职责说明
- 方法签名

**仓储接口文件** (`repository.go`)：
- 聚合的持久化契约
- 查询方法定义
- 不包含具体实现

**领域事件文件** (`event.go`)：
- 领域事件结构定义
- 事件类型常量
- 事件携带数据

**领域错误文件** (`error.go`)：
- 领域特定错误定义
- 错误码和错误消息

#### 2. 规划目录与包

按聚合组织目录，实现高内聚。Go 项目领域层目录结构：

```
internal/modules/{context}/
└── domain/
    ├── {aggregate}/              # 按聚合组织，如 order, product
    │   ├── aggregate.go          # 聚合根结构、工厂方法、核心业务方法
    │   ├── entity.go             # 内部实体定义（若复杂可单独文件）
    │   ├── value_object.go       # 相关值对象定义
    │   ├── service.go            # 领域服务接口
    │   ├── repository.go         # 仓储接口
    │   ├── event.go              # 领域事件定义
    │   └── error.go              # 领域错误定义
    └── shared/                   # 共享领域概念
        ├── value_object.go       # 共享值对象
        └── event.go              # 共享事件
```

**关键原则**：
- `domain/` 目录下的所有文件只包含接口和纯业务逻辑结构
- 不依赖任何外部框架或数据库细节
- 具体实现在 `infrastructure/` 中

**文件组织原则**：
- **简单聚合**：所有内容可以放在 `aggregate.go` 中
- **复杂聚合**：按类型分离到不同文件（entity.go, value_object.go 等）
- **共享概念**：放在 `shared/` 目录下

**产出**：
- 领域层目录结构图
- 领域模型文件说明书：描述每个核心文件应该包含哪些设计元素

**检查清单**：
- [ ] 目录结构清晰，按聚合组织
- [ ] 每个文件职责单一
- [ ] 领域层不依赖基础设施层
- [ ] 接口和实现分离

---

## 设计示例

### 示例：订单聚合设计

#### 第一步：提取领域概念

**名词**：
- 订单（Order）- 实体
- 订单项（OrderItem）- 实体
- 地址（Address）- 值对象
- 价格（Money）- 值对象
- 订单状态（OrderStatus）- 值对象

**动词**：
- 创建订单、添加订单项、计算总价、取消订单

**规则**：
- 订单总金额必须 >= 0
- 订单必须至少包含一个订单项
- 订单项数量必须 > 0

#### 第二步：设计决策

**聚合边界**：
```
订单聚合：
- 聚合根：Order
- 内部成员：OrderItem, Address (值对象)
- 不变式：
  1. 订单总金额 >= 0
  2. 订单至少包含一个订单项
  3. 订单项数量 > 0
  4. 订单总金额 = 所有订单项金额之和
```

**实体与值对象**：
```go
// 实体：Order
type Order struct {
    ID          int64
    UserID      int64
    Status      OrderStatus  // 值对象
    TotalAmount Money        // 值对象
    Items       []OrderItem  // 内部实体
    Address     Address      // 值对象
}

// 值对象：OrderStatus
type OrderStatus string

const (
    OrderStatusPending   OrderStatus = "PENDING"
    OrderStatusPaid      OrderStatus = "PAID"
    OrderStatusCancelled OrderStatus = "CANCELLED"
)

// 值对象：Money
type Money struct {
    Amount   decimal.Decimal
    Currency string
}
```

**领域服务**：
```go
// 需要协调多个聚合，定义为领域服务
type PricingService interface {
    CalculateOrderTotal(ctx context.Context, items []OrderItem) (Money, error)
}
```

#### 第三步：目录结构

```
internal/modules/ordercontext/
└── domain/
    └── order/
        ├── aggregate.go      # Order 聚合根
        ├── entity.go          # OrderItem 实体
        ├── value_object.go    # OrderStatus, Money, Address
        ├── service.go         # PricingService 接口
        ├── repository.go     # OrderRepository 接口
        ├── event.go          # OrderPlacedEvent 等
        └── error.go          # OrderError 定义
```

---

## 质量检查清单

### ✅ 完整性检查
- [ ] 所有用例中的业务概念都已识别
- [ ] 所有业务行为都已分配（实体方法或领域服务）
- [ ] 所有业务规则都已明确为不变约束
- [ ] 所有聚合边界都已明确

### ✅ 设计质量检查
- [ ] 实体和值对象已正确区分
- [ ] 聚合边界合理（不过大也不过小）
- [ ] 领域服务职责清晰（不包含应该属于实体的逻辑）
- [ ] 不变约束可在代码中验证

### ✅ 组织合理性检查
- [ ] 目录结构清晰，按聚合组织
- [ ] 文件职责单一，命名清晰
- [ ] 领域层不依赖基础设施层
- [ ] 接口和实现分离

### ✅ Go 语言特定检查
- [ ] 使用 Go 的命名约定（PascalCase 公开类型，camelCase 私有）
- [ ] 值对象实现了相等性比较方法
- [ ] 错误处理使用 Go 的 error 类型
- [ ] 接口定义清晰，方法签名合理

---

## 最终产出物

完成设计后，应写入 `docs/ddd.md` 第6部分（领域层设计）：

1. **领域模型图**：可视化的图表，展示所有聚合、实体、值对象及其关系
2. **聚合规格文档**：每个聚合一份说明（职责、聚合根、不变约束、领域事件、方法签名）
3. **领域服务契约**：每个领域服务的职责描述和接口定义
4. **目录结构说明**：领域层的目录组织方式和文件规划
5. **值对象定义清单**：所有值对象的属性构成和验证规则
6. **领域层设计文档**：完整的领域层设计内容

> 📝 **重要**：以上内容均写入 `docs/ddd.md` 第6部分，不单独成文件。

---

## 注意事项

1. **领域层是纯业务逻辑**：不依赖外部框架、数据库、网络等基础设施
2. **聚合是事务边界**：聚合内的状态变化必须保持一致，跨聚合操作通过领域事件
3. **值对象不可变**：创建后不能修改，修改时创建新对象
4. **实体有生命周期**：通过唯一标识跟踪，状态可以变化
5. **领域服务协调聚合**：处理跨聚合或复杂的业务逻辑
6. **不变约束必须验证**：在聚合根的方法中验证，违反约束时返回错误
7. **不要滥用接口**：大多数领域服务应直接使用具体实现类，仅在需要多种策略、依赖外部系统或运行时替换时才定义接口

---

## Go 语言最佳实践

### 1. 值对象实现
```go
// 值对象应该是不可变的
type Address struct {
    province string  // 小写开头，包内可见
    city     string
    street   string
    zipCode  string
}

// 构造函数
func NewAddress(province, city, street, zipCode string) (Address, error) {
    // 验证逻辑
    if province == "" || city == "" {
        return Address{}, ErrInvalidAddress
    }
    return Address{
        province: province,
        city:     city,
        street:   street,
        zipCode:  zipCode,
    }, nil
}

// 相等性比较
func (a Address) Equals(other Address) bool {
    return a.province == other.province &&
           a.city == other.city &&
           a.street == other.street &&
           a.zipCode == other.zipCode
}
```

### 2. 实体实现
```go
// 实体有唯一标识和状态
type Order struct {
    id          int64
    userID      int64
    status      OrderStatus
    totalAmount Money
    items       []OrderItem
}

// 工厂方法
func NewOrder(userID int64) (*Order, error) {
    return &Order{
        id:          generateID(),
        userID:      userID,
        status:      OrderStatusPending,
        totalAmount: NewMoney(0, "CNY"),
        items:       make([]OrderItem, 0),
    }, nil
}

// 业务方法（验证不变约束）
func (o *Order) AddItem(item OrderItem) error {
    // 验证不变约束
    if item.Quantity() <= 0 {
        return ErrInvalidItemQuantity
    }
    
    // 业务逻辑
    o.items = append(o.items, item)
    o.recalculateTotal()
    
    return nil
}
```

### 3. 领域服务实现
```go
// ✅ 正确：直接使用具体领域服务（大多数情况）
type PricingService struct {
    discountRepo DiscountRepository
}

func NewPricingService(discountRepo DiscountRepository) *PricingService {
    return &PricingService{discountRepo: discountRepo}
}

func (s *PricingService) CalculateOrderTotal(ctx context.Context, items []OrderItem) (Money, error) {
    // 协调领域对象执行业务逻辑
    total := NewMoney(0, "CNY")
    for _, item := range items {
        total = total.Add(item.SubTotal())
    }
    // 应用折扣
    discount, err := s.discountRepo.FindApplicable(ctx, items)
    if err != nil {
        return total, err
    }
    return total.ApplyDiscount(discount), nil
}

// ✅ 仅在需要多种策略时定义接口
type PricingStrategy interface {
    Calculate(ctx context.Context, items []OrderItem) (Money, error)
}
```

### 4. 仓储接口
```go
// 仓储接口定义在领域层
type OrderRepository interface {
    Save(ctx context.Context, order *Order) error
    FindByID(ctx context.Context, id int64) (*Order, error)
    FindByUserID(ctx context.Context, userID int64) ([]*Order, error)
}

// 实现在基础设施层
```

---

**参考输入**：`docs/ddd.md` 第1、2、4、5部分（及第6部分应用层设计）。

**输出成果**：写入 `docs/ddd.md` 第6部分（领域层设计），包括领域层设计文档、聚合规格、领域服务接口、值对象定义、目录结构。
