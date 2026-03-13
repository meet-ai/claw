---
alwaysApply: false
---
# DDD 代码领域建模：从复杂流程到领域模型

## 🎯 核心目标
将复杂的、过程式的代码重构为清晰的DDD领域模型，提升代码的可维护性、可测试性和业务表达力。

## 📋 适用场景
- ✅ 复杂业务流程（>100行的大函数）
- ✅ 混合业务逻辑和技术实现的代码
- ✅ 难以测试和维护的遗留代码
- ✅ 需要建立领域模型的业务系统

## 🚀 快速开始

### 示例场景：电商订单处理流程

**原始代码（过程式风格）**：
```text
接收订单请求 → 验证用户和商品 → 计算订单金额 → 扣减库存 → 创建订单记录 → 发送确认邮件 → 更新用户积分 → 返回订单确认
```

**目标**：重构为DDD领域模型的协作

步骤1：识别领域概念

名词（可能为实体、值对象）：
- 用户（User）
- 商品（Product）
- 订单（Order）
- 订单项（OrderItem）
- 库存（Inventory）
- 地址（Address）
- 金额（Money）
- 积分（Points）

动词（可能为领域服务或领域行为）：
- 创建订单（createOrder）
- 验证库存（validateInventory）
- 计算金额（calculateTotal）
- 扣减库存（deductInventory）
- 发送通知（sendNotification）
- 更新积分（updatePoints）

步骤2：划定限界上下文（Bounded Context）

根据业务流程和概念关联，我们初步划定：
- 订单上下文（Order Context）：订单创建、管理、状态跟踪
- 库存上下文（Inventory Context）：库存管理、预留、扣减
- 用户上下文（User Context）：用户信息、积分管理
- 通知上下文（Notification Context）：邮件、短信发送

步骤3：识别聚合根和实体

订单上下文：
- 聚合根：Order（包含OrderItem列表和订单状态）

库存上下文：
- 聚合根：InventoryItem（管理特定商品的库存）

用户上下文：
- 聚合根：User（包含用户信息和积分）

通知上下文：
- 聚合根：Notification（管理通知发送）

步骤4：定义值对象

值对象（不可变，无生命周期）：
- Money（金额和货币类型）
- Address（收货地址信息）
- Points（积分数值）
- ProductId（商品标识）
- UserId（用户标识）
- OrderStatus（订单状态枚举）

步骤5：定义领域服务

有些行为不适合放在实体/值对象中，因为它们涉及多个聚合或外部依赖：

text
- PricingService：计算订单价格和优惠（涉及商品价格、促销规则）
- InventoryService：跨商品的库存验证和扣减（涉及多个InventoryItem）
- ShippingService：计算运费和配送方式（涉及地址和商品）
- NotificationService：发送各种通知（邮件、短信等）
步骤6：定义仓储接口

需要持久化的聚合根：
- OrderRepository：存储和检索Order
- InventoryRepository：存储和检索InventoryItem
- UserRepository：存储和检索User

步骤7：定义领域事件

在领域发生某些事情时，发布事件：
- OrderCreated：订单创建完成
- InventoryReserved：库存预留成功
- PaymentCompleted：支付完成
- OrderShipped：订单发货
- OrderDelivered：订单送达

步骤8：重构代码，将流程转换为领域模型协作

原始流程转换为：

text
1. 用户提交订单请求触发OrderService的createOrder方法，验证订单数据。
2. PricingService计算订单总价，应用优惠券和积分抵扣。
3. InventoryService验证并预留库存，确保所有商品都有足够库存。
4. Order聚合根创建订单，设置初始状态为"待支付"。
5. 发布OrderCreated事件，触发支付流程和通知发送。
6. PaymentService处理支付，支付成功后发布PaymentCompleted事件。
7. Order状态更新为"已支付"，InventoryService正式扣减库存。
8. ShippingService安排发货，发布OrderShipped事件。
9. 用户确认收货后，发布OrderDelivered事件，触发积分奖励。
注意：以上事件驱动的方式可以解耦，但也可以使用应用服务来协调。根据复杂度选择。

步骤9：设计应用服务协调用例

如果使用应用服务协调，可以这样：

text
class OrderPlacementAppService {
    placeOrder(customerId, productRequests) {
        // 1. 获取用户信息
        customer = customerRepository.findById(customerId);

        // 2. 获取商品信息并验证
        products = productRepository.findByIds(productRequests.map(p => p.productId));
        validateProducts(products, productRequests);

        // 3. 计算价格
        pricing = pricingService.calculateTotal(products, productRequests);

        // 4. 验证库存
        inventoryService.reserveInventory(products, productRequests);

        // 5. 创建订单
        order = orderFactory.create(customer, products, productRequests, pricing);

        // 6. 保存订单
        orderRepository.save(order);

        // 7. 发送确认通知
        notificationService.sendOrderConfirmation(order);

        return order;
    }
}
步骤10：考虑基础设施

支付网关：实现PaymentGateway接口，由基础设施层提供实现（如StripeAdapter）。

邮件服务：实现EmailService接口，由基础设施层提供实现（如SendGridAdapter）。

仓储实现：实现Repository接口，由基础设施层提供实现（如数据库访问）。

步骤11：编写领域层代码（示例）

注意：以下代码为示例，简化了很多细节。

order.go (聚合根)
type Order struct {
id string
customerId string
items []OrderItem
totalAmount Money
status OrderStatus
shippingAddress Address
}

text
func (o *Order) confirmPayment() error {
    if o.status != OrderStatusPending {
        return errors.New("只能确认待支付订单")
    }
    o.status = OrderStatusPaid
    // 发布事件
    DomainEvents.Publish(OrderPaid{OrderID: o.id})
    return nil
}

func (o *Order) ship() error {
    if o.status != OrderStatusPaid {
        return errors.New("只能发货已支付订单")
    }
    o.status = OrderStatusShipped
    // 发布事件
    DomainEvents.Publish(OrderShipped{OrderID: o.id})
    return nil
}
inventory.go (聚合根)
type InventoryItem struct {
productId string
availableQuantity int
reservedQuantity int
}

text
func (i *InventoryItem) reserve(quantity int) error {
    if i.availableQuantity < quantity {
        return errors.New("库存不足")
    }
    i.reservedQuantity += quantity
    return nil
}

func (i *InventoryItem) confirmReservation(quantity int) {
    i.availableQuantity -= quantity
    i.reservedQuantity -= quantity
}
步骤12：编写领域服务

pricing_service.go
type PricingService struct {
productRepository ProductRepository
promotionService PromotionService
}

text
func (s *PricingService) calculateTotal(products []Product, requests []ProductRequest) (Money, error) {
    // 计算商品总价
    subtotal := Money{Amount: 0, Currency: "CNY"}
    for i, product := range products {
        itemTotal := product.price.multiply(requests[i].quantity)
        subtotal = subtotal.add(itemTotal)
    }

    // 应用促销
    discount := s.promotionService.calculateDiscount(products, requests)
    total := subtotal.subtract(discount)

    // 添加运费
    shipping := s.calculateShipping(products, requests)
    finalTotal := total.add(shipping)

    return finalTotal, nil
}
inventory_service.go
type InventoryService struct {
inventoryRepository InventoryRepository
}

text
func (s *InventoryService) reserveInventory(products []Product, requests []ProductRequest) error {
    for i, product := range products {
        inventory, err := s.inventoryRepository.findByProductId(product.id)
        if err != nil {
            return fmt.Errorf("获取商品库存失败: %w", err)
        }

        if err := inventory.reserve(requests[i].quantity); err != nil {
            return fmt.Errorf("预留库存失败: %w", err)
        }

        s.inventoryRepository.save(inventory)
    }
    return nil
}
步骤13：编写应用服务

order_placement_app_service.go
type OrderPlacementAppService struct {
orderRepository OrderRepository
productRepository ProductRepository
inventoryService InventoryService
pricingService PricingService
notificationService NotificationService
}

text
func (s *OrderPlacementAppService) placeOrder(customerId string, requests []ProductRequest, shippingAddress Address) (*Order, error) {
    // 1. 获取用户信息
    customer, err := s.customerRepository.findById(customerId)
    if err != nil { return nil, fmt.Errorf("获取用户信息失败: %w", err) }

    // 2. 获取商品信息
    products, err := s.productRepository.findByIds(requests.map(r => r.productId))
    if err != nil { return nil, fmt.Errorf("获取商品信息失败: %w", err) }

    // 3. 计算价格
    pricing, err := s.pricingService.calculateTotal(products, requests)
    if err != nil { return nil, fmt.Errorf("计算价格失败: %w", err) }

    // 4. 验证库存并预留
    if err := s.inventoryService.reserveInventory(products, requests); err != nil {
        return nil, fmt.Errorf("库存预留失败: %w", err)
    }

    // 5. 创建订单
    order, err := OrderFactory.create(customer, products, requests, pricing, shippingAddress)
    if err != nil { return nil, fmt.Errorf("创建订单失败: %w", err) }

    // 6. 保存订单
    if err := s.orderRepository.save(order); err != nil {
        return nil, fmt.Errorf("保存订单失败: %w", err)
    }

    // 7. 发送确认通知
    s.notificationService.sendOrderConfirmation(order)

    return order, nil
}
步骤14：迁移策略

不要一次性重写所有代码。可以逐步迁移：

text
1. 先识别出领域模型，编写核心领域对象（实体、值对象、领域服务）并编写单元测试。
2. 将原有流程中的一部分替换为新的领域模型，确保测试通过。
3. 逐步替换，直到整个流程都使用领域模型。
总结：

从复杂流程到DDD领域建模的步骤：

text
1. 识别名词和动词，提取领域概念。
2. 划定限界上下文。
3. 识别聚合根和实体。
4. 定义值对象。
5. 定义领域服务。
6. 定义仓储接口。
7. 定义领域事件。
8. 设计应用服务协调用例。
9. 考虑基础设施实现。
10. 编写领域层代码。
11. 编写应用层代码。
12. 逐步迁移。
这个过程是迭代的，可能需要多次调整。关键是保持领域模型与业务需求一致，并且通过模型能够清晰地表达业务逻辑。

从复杂流程到DDD领域建模：13步实战指南
一、准备阶段：理解现状（1-2天）
步骤1：绘制现有流程图
目标：先把混乱的代码变成一张看得懂的图

markdown
# 画图工具（任选其一）：
1. 白板 + 便利贴（最推荐）
2. Draw.io / Mermaid（可视化）
3. 纸笔（最简单）

# 怎么画：
1. 从入口函数开始
2. 用方框表示每个函数/方法
3. 用箭头表示调用关系
4. 用不同颜色标记：
   - 红色：外部调用（数据库、API等）
   - 蓝色：业务逻辑
   - 绿色：数据转换
步骤2：标记"异味"点
目标：找到需要重构的地方

markdown
# 需要标记的问题：
✅ 一个函数超过100行
✅ 函数名看不出做什么（如：doWork, processData）
✅ 参数超过5个
✅ 嵌套超过3层
✅ 一个类里既有业务逻辑又有技术代码

# 用便利贴标记：
🔴 代码太长
🟡 职责不清  
🟢 外部依赖
🔵 业务核心
二、领域发现阶段（3-5天）
步骤3：提取业务名词
目标：找到业务概念

go
// 从代码中提取名词（实体/值对象候选）
func ProcessOrder(userID string, items []Item, paymentInfo Payment) error {
    // 名词：Order, User, Item, Payment
    // 这些都是业务概念
}

// 提取技巧：
// 1. 查看函数参数和返回值
// 2. 查看数据库表名
// 3. 查看API接口
步骤4：识别业务动词
目标：找到业务行为

go
// 从代码中提取动词（领域服务候选）
func createOrder()        // 创建订单
func calculateTotal()     // 计算总价
func validateItems()      // 验证商品
func processPayment()     // 处理支付
func sendConfirmation()   // 发送确认

// 提取技巧：
// 1. 看函数名
// 2. 看代码注释
// 3. 看错误信息
步骤5：绘制业务概念图
目标：理清业务关系












三、界限上下文划分（2-3天）
步骤6：识别业务边界
目标：找到自然的分界线

markdown
# 问这些问题：
1. 这些概念会一起变化吗？
2. 这些概念被不同团队负责吗？
3. 这些概念有自己的专属术语吗？

# 你的电商系统示例：
- 订单管理：订单创建、状态跟踪、订单项管理
- 库存管理：商品库存、预留、扣减
- 用户管理：用户信息、积分、收货地址
- 支付管理：支付处理、退款、账单
- 物流管理：发货、配送、签收
步骤7：创建上下文映射图
目标：明确上下文之间的关系

markdown
# 上下文映射示例：
[对话上下文] --- 上游 ---> [规划上下文]
          ↓
      （传递意图）
          
[规划上下文] --- 下游 ---> [执行上下文]
          ↓
    （传递执行计划）
          
[知识上下文] <--- 支持 --- [所有上下文]
四、核心建模阶段（5-7天）
步骤8：设计聚合根
目标：找到每个上下文的"老大"

go
// 问这个问题：谁能代表这个业务场景？
// 示例：电商系统
type Order struct {          // 聚合根：订单是订单管理的核心
    ID        string
    Items     []OrderItem    // 实体：订单项
    Status    OrderStatus    // 值对象：状态
    CreatedAt time.Time
}

// 你的电商系统：
type Order struct {    // 聚合根：订单
    ID         string
    Messages   []Message      // 实体：消息
    Intent     Intent         // 值对象：意图
    Status     ConvStatus
}

type Plan struct {           // 聚合根：计划
    ID         string
    Goal       string
    Tasks      []Task        // 实体：任务
    Status     PlanStatus
}
步骤9：设计值对象
目标：设计不可变的业务概念

go
// 值对象特点：不可变，无ID，代表一个概念
type Money struct {          // 值对象：金额
    Amount   float64
    Currency string
    
    func Add(other Money) (Money, error) {
        // 验证货币相同
        // 返回新对象，不修改原对象
    }
}

type Email struct {          // 值对象：邮箱
    value string
    
    func NewEmail(addr string) (Email, error) {
        // 验证邮箱格式
    }
}

// 你的电商系统值对象：
type Money struct {          // 金额
    Amount   float64         // 数值
    Currency string          // 货币类型，如"CNY", "USD"
}

type Address struct {         // 地址
    Street     string        // 街道
    City       string        // 城市
    Province   string        // 省份
    PostalCode string        // 邮编
    Country    string        // 国家
}
步骤10：设计领域服务
目标：设计不属于任何实体的业务逻辑

go
// 问这个问题：这个逻辑属于谁？不属于任何实体 → 领域服务
type OrderService struct {
    // 职责：协调多个实体完成复杂业务
}

func (s *OrderService) CreateOrder(
    customer Customer,
    items []CartItem,
) (*Order, error) {
    // 1. 验证库存（需要Product实体）
    // 2. 计算价格（需要PriceCalculator）
    // 3. 创建订单（Order实体）
    // 4. 发送通知（需要NotificationService）
    // 这是领域服务该做的！
}

// 你的电商系统领域服务：
type PricingService struct {
    // 职责：计算订单价格、优惠和运费
}

func (s *PricingService) CalculateTotal(
    items []OrderItem,
    shippingAddress Address,
) (*PricingResult, error) {
    // 计算商品总价、应用优惠券、计算运费
    // 返回包含所有价格明细的结果
}

type InventoryService struct {
    // 职责：管理库存预留和扣减
}

func (s *InventoryService) ReserveItems(
    items []OrderItem,
) error {
    // 为订单预留库存，确保所有商品都有足够库存
    // 如果预留失败，需要回滚已预留的部分
}
五、实施重构阶段（7-10天）
步骤11：从小处开始重构
目标：先改一个简单但完整的流程

go
// 选择标准：
// 1. 相对独立
// 2. 业务价值明确
// 3. 代码不太复杂

// 重构步骤：
// 1. 创建领域对象
// 2. 编写测试
// 3. 替换旧代码
// 4. 验证功能

// 示例：先重构"意图识别"
// 旧代码：
func ProcessMessage(msg string) string {
    // 一大坨逻辑...
}

// 新代码：
type IntentService struct{}

func (s *IntentService) Analyze(msg string) (Intent, error) {
    // 使用领域对象
}
步骤12：建立分层架构
目标：分离关注点

go
// 正确的分层：
// presentation/     用户界面
// application/      应用服务（协调）
// domain/          领域层（核心）
// infrastructure/  基础设施

// 错误的分层：
// models/          贫血模型
// services/        上帝服务
// utils/           工具类地狱
步骤13：渐进式替换
目标：逐步替换，不搞大爆炸

go
// 策略：先外围，后核心
// 第1周：建立领域层，写测试
// 第2周：替换简单功能
// 第3周：替换核心流程
// 第4周：优化和清理

// 技巧：使用适配器模式桥接新旧代码
type LegacyAdapter struct {
    newService *OrderService
}

func (a *LegacyAdapter) OldMethod(input string) string {
    // 调用新领域服务
    result, _ := a.newService.Process(input)
    // 转换成旧格式
    return convertToLegacyFormat(result)
}
六、实用技巧和工具
技巧1：使用四色建模法
markdown
# 四色建模（彩色便利贴）：
🟡 黄色：时刻（何时发生，如：下单时间）
🟢 绿色：参与方（谁参与，如：客户、商家）
🔵 蓝色：描述（是什么，如：商品、订单）
🔴 红色：规则（业务规则，如：满减规则）
技巧2：事件风暴工作坊
markdown
# 事件风暴步骤：
1. 贴出所有"已发生"的事件
   - "订单已创建"
   - "支付已成功"
   - "商品已发货"

2. 找出触发事件的动作
   - "创建订单"
   - "发起支付"
   - "确认发货"

3. 找出执行动作的角色
   - 客户
   - 系统
   - 客服

4. 找出业务规则
   - 库存必须大于0
   - 金额必须大于0
技巧3：代码分析工具
bash
# 1. 找长函数
grep -n "func " *.go | awk -F: '{print $1}' | xargs wc -l | sort -nr

# 2. 找循环依赖
go list -json ./... | jq '.Deps[]' | sort | uniq -c | sort -nr

# 3. 找高频词汇（业务概念）
grep -o "\b[A-Z][a-z]*\b" *.go | sort | uniq -c | sort -nr | head -20
七、你的电商系统具体案例
当前流程分析
text
现有流程：
1. OrderService.CreateOrder() [150行的大函数]
2. 里面验证库存、计算价格、扣减库存、发送邮件
3. 混合了业务逻辑和技术细节
重构计划
markdown
## 第1阶段：识别领域（2天）
- [ ] 提取名词：Order, Product, Inventory, Customer, Payment
- [ ] 提取动词：CreateOrder, ValidateInventory, CalculatePrice, SendNotification
- [ ] 绘制业务概念图

## 第2阶段：划分边界（2天）
- [ ] 订单上下文（Order）
- [ ] 库存上下文（Inventory）
- [ ] 用户上下文（User）
- [ ] 支付上下文（Payment）
- [ ] 通知上下文（Notification）

## 第3阶段：设计模型（3天）
- [ ] 设计聚合根：Order, InventoryItem, User, Payment
- [ ] 设计值对象：Money, Address, OrderStatus, PaymentMethod
- [ ] 设计领域服务：PricingService, InventoryService, NotificationService

## 第4阶段：实施重构（5天）
- [ ] 先重构价格计算（最简单）
- [ ] 再重构库存管理
- [ ] 最后重构订单创建流程
具体代码示例
go
// 重构前：一个大函数
func CreateOrder(customerId string, items []OrderItemRequest) (*Order, error) {
    // 1. 验证用户存在
    // 2. 验证商品存在且有库存
    // 3. 计算订单总价和优惠
    // 4. 扣减库存
    // 5. 创建订单记录
    // 6. 发送确认邮件
    // 共150行，混合了所有逻辑
}

// 重构后：分层清晰
// application/order_service.go
type OrderApplicationService struct {
    orderRepository     OrderRepository
    inventoryService    InventoryService
    pricingService      PricingService
    notificationService NotificationService
}

func (s *OrderApplicationService) PlaceOrder(customerId string, requests []OrderItemRequest) (*Order, error) {
    // 1. 验证库存
    if err := s.inventoryService.ReserveItems(requests); err != nil {
        return nil, fmt.Errorf("库存不足: %w", err)
    }

    // 2. 计算价格
    pricing, err := s.pricingService.CalculateTotal(requests, shippingAddress)
    if err != nil {
        return nil, fmt.Errorf("价格计算失败: %w", err)
    }

    // 3. 创建订单
    order, err := s.createOrderAggregate(customerId, requests, pricing)
    if err != nil {
        return nil, fmt.Errorf("订单创建失败: %w", err)
    }

    // 4. 保存订单
    if err := s.orderRepository.Save(order); err != nil {
        return nil, err
    }

    // 5. 发送通知
    s.notificationService.SendOrderConfirmation(order)

    return order, nil
}

// domain/order.go
type Order struct {
    id         string
    customerId string
    items      []OrderItem
    totalAmount Money
    status     OrderStatus
}

func (o *Order) ConfirmPayment() error {
    if o.status != OrderStatusPending {
        return errors.New("只能确认待支付订单")
    }
    o.status = OrderStatusPaid
    DomainEvents.Publish(OrderPaid{OrderID: o.id})
    return nil
}
八、常见问题和解决方案
问题1：贫血模型（只有getter/setter）
go
// ❌ 错误：只有数据，没有行为
type Order struct {
    ID     string
    Status string
}

// ✅ 正确：有业务行为
type Order struct {
    id     string
    status OrderStatus  // 私有字段
    
    func Cancel(reason string) error {
        if !s.canCancel() {
            return errors.New("不能取消")
        }
        s.status = StatusCancelled
        // 发布领域事件
        DomainEvents.Publish(OrderCancelled{OrderID: s.id})
    }
}
问题2：上帝服务（一个服务做所有事）
go
// ❌ 错误：一个服务几百个方法
type OrderService struct {
    // 做了所有事情
}

// ✅ 正确：职责分离
type OrderCreationService struct{}
type OrderPaymentService struct{}
type OrderFulfillmentService struct{}
问题3：技术细节混入业务
go
// ❌ 错误：业务代码里有SQL
func (s *OrderService) CreateOrder() error {
    // 业务逻辑...
    db.Query("INSERT INTO orders...")  // SQL混入
    // 业务逻辑...
}

// ✅ 正确：通过仓储接口
type OrderRepository interface {
    Save(order *Order) error
}

func (s *OrderService) CreateOrder() error {
    // 只关注业务
    order := NewOrder(...)
    // 调用仓储，不关心实现
    return s.repository.Save(order)
}
九、验收标准
完成领域建模的标志
markdown
✅ 能向业务专家解释模型，他们听得懂
✅ 每个类/方法名字都来自业务语言
✅ 可以单独测试领域逻辑，不用启动数据库
✅ 技术细节（数据库、API等）被隔离
✅ 修改业务规则时，只需要改领域层
检查清单
markdown
## 概念清晰度
- [ ] 能说清每个聚合根代表什么业务概念
- [ ] 能说清每个值对象的业务含义
- [ ] 能说清每个领域服务的职责

## 技术隔离
- [ ] 领域层不引用任何技术框架
- [ ] 领域层不直接调用数据库
- [ ] 领域层不直接调用外部API

## 可测试性
- [ ] 能为每个聚合根写单元测试
- [ ] 测试不需要外部依赖
- [ ] 测试能快速运行（<100ms）

## 业务表达
- [ ] 代码读起来像业务文档
- [ ] 方法名反映业务意图
- [ ] 错误信息使用业务语言
十、时间估算和建议
对于中等复杂系统
text
第1周：理解和分析
  第1-2天：绘制现状图
  第3-5天：识别领域概念
  
第2周：设计模型
  第6-7天：划分界限上下文
  第8-10天：设计聚合根和值对象
  
第3周：实施重构
  第11-13天：重构核心领域
  第14-15天：建立分层架构
  
第4周：优化和测试
  第16-18天：编写测试
  第19-20天：性能优化和文档
给你的建议
text
📌 从订单创建这个核心流程开始重构
📌 先建立Order、InventoryItem等聚合根
📌 实现PricingService和InventoryService领域服务
📌 逐步将大函数拆分为应用服务+领域对象的协作
📌 写测试！写测试！写测试！
📌 文档随着代码一起更新