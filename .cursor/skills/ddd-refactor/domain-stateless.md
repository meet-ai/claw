---
alwaysApply: false
---
如果领域服务有状态，说明设计出现了严重问题！这是DDD中的一个红色警报。

这意味着什么？
1. 违背了DDD的核心设计原则
csharp
// ❌ 领域服务持有状态 = 职责错位
public class OrderService {
    private ShoppingCart _currentCart;  // 状态属于Cart实体，不该在服务里
    private User _currentUser;         // 状态属于User实体，不该在服务里
    
    public void AddToCart(Product product) {
        _currentCart.Add(product);  // 操作内部状态
    }
}
问题：领域服务变成了状态容器，而不是行为协调者。

2. 违反了单一职责原则（SRP）
有状态的服务至少有两个职责：

执行领域逻辑

管理内部状态

csharp
// ❌ 一个服务，多个职责
public class WorkflowService {
    // 职责1：业务逻辑处理
    public void ProcessStep(Workflow workflow) { ... }
    
    // 职责2：状态管理（不该有的）
    private WorkflowState _state;
    public void SaveState() { ... }
    public void LoadState() { ... }
}
3. 破坏了可测试性
csharp
[Test]
public void TestOrderProcessing() {
    var service = new OrderService();
    
    // 第一次调用
    service.ProcessOrder(order1);  // 内部状态改变
    
    // 第二次调用 - 结果依赖第一次的状态！
    service.ProcessOrder(order2);  // 测试不可预测
    
    // 为了测试，必须知道内部状态并重置
    // 这使得测试变得脆弱和复杂
}
对比无状态服务测试：

csharp
[Test]
public void TestOrderProcessing() {
    var service = new OrderService();
    
    // 每次测试都是独立的
    var result1 = service.ProcessOrder(order1);  // 不依赖任何状态
    var result2 = service.ProcessOrder(order2);  // 完全独立
    
    Assert.AreEqual(expected1, result1);
    Assert.AreEqual(expected2, result2);
}
具体问题分析
场景1：服务变成"上帝对象"
csharp
// ❌ 有状态的服务常常变成上帝对象
public class OrderManagementService {
    private List<Order> _pendingOrders;  // 管理订单状态
    private List<Customer> _activeCustomers;  // 管理客户状态
    private Dictionary<int, Inventory> _inventory;  // 管理库存状态
    
    // 现在这个服务知道一切，控制一切
    // 违反"高内聚，低耦合"
}
问题：服务掌握了太多状态，变成了系统的单点故障和瓶颈。

场景2：隐含的业务规则
csharp
public class DiscountService {
    private Dictionary<DateTime, int> _dailyUsage = new();
    
    public decimal CalculateDiscount(Order order) {
        var today = DateTime.Today;
        var usage = _dailyUsage.GetValueOrDefault(today, 0);
        
        if (usage > 100) {
            return 0m;  // ❌ 隐含规则："每天最多100次折扣"
        }
        
        _dailyUsage[today] = usage + 1;
        return order.Total * 0.1m;
    }
}
问题：业务规则（每天100次限制）被隐藏在服务状态中，而不是显式表达。

深层含义：架构层面的问题
1. 领域模型贫血
csharp
// ❌ 状态在服务中，实体变成贫血对象
public class Order {
    public decimal Total { get; set; }  // 只有数据，没有行为
}

public class OrderService {
    private Order _currentOrder;
    
    public void AddItem(Product product) {
        _currentOrder.Total += product.Price;  // 业务逻辑在服务中
    }
}
说明：真正的业务逻辑应该属于Order实体：

csharp
// ✅ 正确的设计：状态和行为在实体中
public class Order {
    private List<LineItem> _items;
    public decimal Total => _items.Sum(i => i.Subtotal);
    
    public void AddItem(Product product, int quantity) {
        // 业务逻辑在实体内部
        _items.Add(new LineItem(product, quantity));
    }
}

public class OrderService {
    // 无状态，只协调
    public void AddItemToOrder(Order order, Product product) {
        order.AddItem(product, 1);  // 调用实体的行为
    }
}
2. 事务边界模糊
csharp
// ❌ 状态在服务内存中，事务难以管理
public class ShoppingCartService {
    private ShoppingCart _cart;
    private User _user;
    
    public void Checkout() {
        // 这些操作可能跨多个事务
        ProcessPayment(_cart, _user);
        UpdateInventory(_cart);
        CreateOrder(_cart);
        // 如果失败，服务状态可能不一致
    }
}
对比：

csharp
// ✅ 状态在数据库中，事务清晰
public class ShoppingCartService {
    public void Checkout(int cartId, int userId) {
        using var transaction = _dbContext.BeginTransaction();
        try {
            var cart = _cartRepo.GetById(cartId);
            var user = _userRepo.GetById(userId);
            
            ProcessPayment(cart, user);
            UpdateInventory(cart);
            CreateOrder(cart);
            
            transaction.Commit();
        } catch {
            transaction.Rollback();
            throw;
        }
    }
}
紧急补救方案
如果发现领域服务有状态，立即问：
csharp
// 判断流程：
1. 这个状态是业务流程的一部分吗？
   - 是 → 封装为实体或值对象
   
2. 这个状态是缓存吗？
   - 是 → 移到基础设施层（Redis/内存缓存）
   
3. 这个状态是用户会话吗？
   - 是 → 使用Session或Token
   
4. 这个状态是临时计算中间结果吗？
   - 是 → 作为方法参数传递

5. 这个状态是配置吗？
   - 是 → 注入配置对象
重构示例
有状态服务 → 无状态服务
csharp
// ❌ 重构前：有状态的Session管理服务
public class UserSessionService {
    private Dictionary<string, UserSession> _sessions = new();
    
    public UserSession GetOrCreateSession(string token) {
        if (!_sessions.TryGetValue(token, out var session)) {
            session = new UserSession(token);
            _sessions[token] = session;
        }
        return session;
    }
    
    // 清理过期session的方法
    public void CleanupExpiredSessions() {
        // 内部状态管理
    }
}

// ✅ 重构后：无状态服务 + 外部存储
public class UserSessionService {
    private readonly ISessionRepository _sessionRepo;
    private readonly ISessionCache _cache;  // 基础设施
    
    public UserSession GetOrCreateSession(string token) {
        // 尝试从缓存获取
        var session = _cache.Get<UserSession>(token);
        if (session == null) {
            // 从持久化存储获取
            session = _sessionRepo.GetByToken(token) ?? CreateNewSession(token);
            _cache.Set(token, session, TimeSpan.FromHours(1));
        }
        return session;
    }
}

// Session清理移到单独的HostedService（后台任务）
public class SessionCleanupService : BackgroundService {
    protected override async Task ExecuteAsync(CancellationToken stoppingToken) {
        while (!stoppingToken.IsCancellationRequested) {
            await _sessionRepo.CleanupExpiredSessionsAsync();
            await Task.Delay(TimeSpan.FromHours(1), stoppingToken);
        }
    }
}
总结：领域服务有状态说明的深层问题
问题	说明	解决方案
职责错位	服务承担了实体的职责	将状态和行为移到实体中
隐含业务规则	规则藏在状态变化中	显式表达规则，使用Specification模式
并发问题	状态在多线程下不安全	使用锁或移除外状态
测试困难	测试依赖调用顺序	重构为纯函数式服务
可伸缩性差	状态绑定了服务实例	状态外化到共享存储
事务管理复杂	内存状态难以回滚	状态持久化，使用数据库事务
一句话总结
如果领域服务有状态，说明：

"你把应该放在实体中的业务状态，错误地放在了服务中；或者把应该放在基础设施层的技术状态，错误地放在了领域层。"

这违反了DDD的核心分层原则，必须立即重构！

