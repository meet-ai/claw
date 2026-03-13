---
alwaysApply: false
---
## 关键逻辑（Go）

- **组合优于继承**：持有一组依赖（struct 字段），通过接口调用，不靠嵌入继承。
- **面向接口**：依赖 `interface{}`，由调用方注入实现；新增行为 = 新实现 + 注入，不改原类型。
- **构造注入**：依赖在构造函数/New 中传入，聚合根/领域服务只持有接口。
- **单一职责**：每个接口/实现只做一件事；组合多接口完成流程。
- **可插拔**：策略/规则用接口 + 多实现，通过 map 或 slice 注册，运行时选择。

```go
// 1. 组合：持有一组接口，不嵌入
type Order struct {
    ID         string
    AuditInfo  AuditInfo      // 值对象
    Items      []OrderItem
    CustomerID string
}

// 2. 策略：接口 + 多实现，按类型选择
type PaymentStrategy interface {
    Process(req PaymentRequest) (PaymentResult, error)
    Supports(method PaymentMethod) bool
}
type CreditCardStrategy struct{ gateway CardGateway }
func (s *CreditCardStrategy) Supports(m PaymentMethod) bool { return m.Type == TypeCreditCard }
func (s *CreditCardStrategy) Process(req PaymentRequest) (PaymentResult, error) { ... }

// 3. 工厂/注册：组合时注入策略
type PaymentFactory struct {
    strategies map[PaymentType]PaymentStrategy // 或 []PaymentStrategy 遍历 Supports
}
func (f *PaymentFactory) CreatePayment(amount Money, method PaymentMethod) *Payment {
    p := &Payment{Amount: amount, Method: method}
    for _, s := range f.strategies {
        if s.Supports(method) { p.strategy = s; break }
    }
    return p
}

// 4. 领域服务：组合多个 Port 接口
type OrderProcessingService struct {
    inventory InventoryService
    pricing   PricingService
    shipping  ShippingService
    payment   PaymentService
}
func (s *OrderProcessingService) ProcessOrder(ctx context.Context, order *Order) (*OrderResult, error) {
    if err := s.inventory.Reserve(ctx, order.Items); err != nil { return nil, err }
    total := s.pricing.CalculateTotal(order)
    ship := s.shipping.SelectOption(order)
    result, err := s.payment.Process(ctx, order, total)
    if err != nil { return nil, err }
    return &OrderResult{Total: total, Shipping: ship, Payment: result}, nil
}

// 5. 可插拔规则：接口 + slice 注入
type BusinessRule interface {
    Evaluate(ctx RuleContext) bool
    Message() string
}
type OrderValidator struct{ rules []BusinessRule }
func (v *OrderValidator) Validate(order *Order) error {
    ctx := buildContext(order)
    for _, r := range v.rules {
        if !r.Evaluate(ctx) { return errors.New(r.Message()) }
    }
    return nil
}
```

- **对比**：继承（Go 用嵌入）→ 类型固定、紧耦合；组合（持接口）→ 可替换、易测、易扩展。

---

1. 组合模式的核心思想
组合是通过持有对象引用而不是继承来实现功能扩展：

java
// 继承方式（DDD中不推荐）
public class Order extends AuditableEntity {
    // Order继承了审计功能
}

// 组合方式（DDD推荐）
public class Order {
    private AuditInfo auditInfo;  // 持有审计对象的引用
    private List<OrderItem> items;
    private CustomerId customerId;
    
    // 通过委托使用审计功能
    public AuditInfo getAuditInfo() {
        return auditInfo;
    }
}
2. 完整示例：支付系统的组合设计
传统继承方式
java
// 继承层次 - 问题：类膨胀，难以维护
abstract class Payment {
    protected Money amount;
    
    abstract void process();
    abstract void refund();
    abstract void validate();
}

class CreditCardPayment extends Payment {
    // 实现所有方法
}

class PayPalPayment extends Payment {
    // 实现所有方法
}

class WeChatPayment extends Payment {
    // 实现所有方法
}
// 每增加一种支付方式，就要创建一个新类
DDD组合方式
java
// 1. 定义支付策略接口
public interface PaymentStrategy {
    PaymentResult process(PaymentRequest request);
    boolean supports(PaymentType type);
}

// 2. 具体策略实现
@Component
public class CreditCardStrategy implements PaymentStrategy {
    private final CardValidator validator;
    
    @Override
    public PaymentResult process(PaymentRequest request) {
        validator.validate(request.getCardInfo());
        return gateway.charge(request);
    }
    
    @Override
    public boolean supports(PaymentType type) {
        return type == PaymentType.CREDIT_CARD;
    }
}

@Component  
public class PayPalStrategy implements PaymentStrategy {
    private final PayPalClient client;
    
    @Override
    public PaymentResult process(PaymentRequest request) {
        return client.createPayment(request);
    }
    
    @Override
    public boolean supports(PaymentType type) {
        return type == PaymentType.PAYPAL;
    }
}

// 3. 支付聚合根（使用组合）
public class Payment {
    private PaymentId id;
    private Money amount;
    private PaymentStatus status;
    private PaymentMethod method;  // 组合：支付方式信息
    
    // 持有外部服务的引用
    private transient PaymentStrategy strategy;
    
    public Payment(Money amount, PaymentMethod method) {
        this.amount = amount;
        this.method = method;
        this.status = PaymentStatus.PENDING;
    }
    
    // 注入策略（可通过工厂或依赖注入）
    public void setStrategy(PaymentStrategy strategy) {
        this.strategy = strategy;
    }
    
    public void process() {
        // 使用组合的策略对象
        PaymentResult result = strategy.process(
            new PaymentRequest(this.id, this.amount, this.method)
        );
        this.status = result.isSuccess() 
            ? PaymentStatus.COMPLETED 
            : PaymentStatus.FAILED;
    }
}

// 4. 支付工厂（负责组合对象）
@Service
public class PaymentFactory {
    private final Map<PaymentType, PaymentStrategy> strategies;
    
    public PaymentFactory(List<PaymentStrategy> strategyList) {
        // 自动发现所有策略
        strategies = strategyList.stream()
            .collect(Collectors.toMap(
                s -> s.supports(),
                s -> s
            ));
    }
    
    public Payment createPayment(Money amount, PaymentMethod method) {
        Payment payment = new Payment(amount, method);
        PaymentStrategy strategy = strategies.get(method.getType());
        payment.setStrategy(strategy);
        return payment;
    }
}
3. 领域服务中的组合
java
// 订单处理服务 - 组合多个领域能力
@Service
public class OrderProcessingService {
    private final InventoryService inventoryService;  // 组合库存服务
    private final PricingService pricingService;      // 组合定价服务
    private final ShippingService shippingService;    // 组合物流服务
    private final PaymentService paymentService;      // 组合支付服务
    
    public OrderProcessingService(
        InventoryService inventoryService,
        PricingService pricingService,
        ShippingService shippingService,
        PaymentService paymentService
    ) {
        this.inventoryService = inventoryService;
        this.pricingService = pricingService;
        this.shippingService = shippingService;
        this.paymentService = paymentService;
    }
    
    public OrderResult processOrder(Order order) {
        // 使用组合的服务协同工作
        inventoryService.reserve(order.getItems());
        Money total = pricingService.calculateTotal(order);
        ShippingOption shipping = shippingService.selectOption(order);
        PaymentResult payment = paymentService.process(order, total);
        
        return new OrderResult(total, shipping, payment);
    }
}
4. 聚合根内部的组合
java
// 订单聚合根 - 内部使用组合
public class Order {
    private OrderId id;
    private CustomerId customerId;
    private OrderStatus status;
    
    // 组合：订单项列表
    private List<OrderItem> items = new ArrayList<>();
    
    // 组合：配送信息
    private ShippingInfo shippingInfo;
    
    // 组合：支付信息
    private PaymentInfo paymentInfo;
    
    // 组合：促销信息
    private List<Promotion> appliedPromotions = new ArrayList<>();
    
    // 通过添加组件来扩展功能
    public void addItem(Product product, Quantity quantity) {
        OrderItem item = new OrderItem(product, quantity);
        items.add(item);
    }
    
    public void applyPromotion(Promotion promotion) {
        if (promotion.isApplicable(this)) {
            appliedPromotions.add(promotion);
            recalculateTotal();
        }
    }
    
    public void setShipping(ShippingInfo shipping) {
        this.shippingInfo = shipping;
    }
}
5. 值对象的组合
java
// 地址值对象 - 组合多个简单值
public class Address {
    private final String street;
    private final String city;
    private final String postalCode;
    private final Country country;
    
    // 组合验证逻辑
    private final transient AddressValidator validator;
    
    public Address(String street, String city, String postalCode, Country country) {
        this.street = street;
        this.city = city;
        this.postalCode = postalCode;
        this.country = country;
        this.validator = new AddressValidator();
        
        validator.validate(this); // 使用组合的验证器
    }
    
    // 组合格式化功能
    public String format() {
        AddressFormatter formatter = new AddressFormatter();
        return formatter.format(this);
    }
}
6. 组合的优势对比
特性	继承	组合
灵活性	编译时固定	运行时动态
耦合度	高（父子紧耦合）	低（接口松耦合）
扩展性	需要修改类层次	添加新组件即可
测试	需要测试整个层次	可单独测试组件
复用	白盒复用（了解父类）	黑盒复用（只关注接口）
7. 实际应用：可插拔的业务规则
java
// 业务规则接口
public interface BusinessRule {
    boolean evaluate(Context context);
    String getMessage();
}

// 具体规则实现
public class StockAvailabilityRule implements BusinessRule {
    public boolean evaluate(Context context) {
        return context.getProduct().getStock() >= context.getQuantity();
    }
}

public class CreditLimitRule implements BusinessRule {
    public boolean evaluate(Context context) {
        return context.getCustomer().getCredit() >= context.getAmount();
    }
}

// 使用组合的规则引擎
public class OrderValidator {
    private final List<BusinessRule> rules;
    
    public OrderValidator(List<BusinessRule> rules) {
        this.rules = rules;
    }
    
    public ValidationResult validate(Order order) {
        Context context = createContext(order);
        
        for (BusinessRule rule : rules) {
            if (!rule.evaluate(context)) {
                return ValidationResult.failed(rule.getMessage());
            }
        }
        
        return ValidationResult.success();
    }
    
    // 可动态添加规则
    public void addRule(BusinessRule rule) {
        rules.add(rule);
    }
}
总结：DDD中的组合思维
持有引用而非继承：对象通过持有其他对象的引用来获得功能

面向接口编程：依赖抽象接口，而不是具体实现

依赖注入：通过构造函数或方法注入依赖

单一职责：每个组件只负责一个明确的功能

开闭原则：通过添加新组件扩展功能，而不是修改现有代码

java
// 典型的DDD组合模式
public class OrderService {
    // 组合各种领域服务和仓储
    private final OrderRepository orderRepository;
    private final InventoryService inventoryService;
    private final PaymentGateway paymentGateway;
    private final NotificationService notificationService;
    
    // 通过构造函数注入所有依赖
    public OrderService(
        OrderRepository orderRepository,
        InventoryService inventoryService,
        PaymentGateway paymentGateway,
        NotificationService notificationService
    ) {
        this.orderRepository = orderRepository;
        this.inventoryService = inventoryService;
        this.paymentGateway = paymentGateway;
        this.notificationService = notificationService;
    }
    
    // 业务方法：组合多个组件协同工作
    public Order placeOrder(CreateOrderCommand command) {
        Order order = createOrder(command);
        inventoryService.reserve(order.getItems());
        paymentGateway.charge(order);
        orderRepository.save(order);
        notificationService.sendOrderConfirmation(order);
        
        return order;
    }
}
这就是DDD中"用组合实现功能扩展"的核心思想：将复杂系统分解为多个单一职责的组件，然后通过组合这些组件来构建复杂的领域行为，而不是通过继承层次来扩展功能。