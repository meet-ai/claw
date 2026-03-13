---
alwaysApply: false
---

# DDD 重构指南：从过程式代码到领域模型

## 核心目标

将复杂的过程式代码重构为优雅的领域模型，让领域层变得丰厚，提升代码的可维护性和可测试性。

---

## 第一部分：系统级重构流程（渐进式、可迭代）

### 第一步：理解现有代码，建立业务全景图

画出当前流程：用流程图或时序图画出这个长流程的所有步骤。

### 第二步：理解业务流程和核心功能，进行动词名词建模

深入详细理解整个业务流程，识别业务流程中的核心功能。

**识别业务名词和动词**：

- **名词**（可能成为实体、值对象、聚合）：如 订单、客户、支付单、库存批次、配送单。
- **动词**（可能成为领域服务、应用服务或实体的方法）：如 创建订单、分配库存、发起支付、核销优惠券。

**核心功能识别**：

分析业务流程中的核心业务能力，这些能力通常对应：
- 核心业务用例（Use Case）
- 关键业务规则（Business Rules）
- 重要业务决策点（Decision Points）

与业务专家沟通：验证你识别的名词和动词是否与业务人员的概念一致。这是建立"通用语言"的起点。
**识别需要依赖哪些数据和功能,工具, 需要依赖另一个领域模块的

### 第三步：识别限界上下文（Bounded Context）

分析流程中涉及的概念是否属于同一个业务边界。

关键问题：订单 在"销售上下文"和"物流上下文"中的含义和属性是否完全相同？如果不是，就应该考虑划分为不同的限界上下文。

对于单流程应用，初期可以聚焦于一个核心限界上下文，将与核心域无关的次要逻辑剥离到独立的上下文或模块中。

### 第四步：领域建模（核心步骤）

**识别聚合根**：

寻找流程中具有全局唯一标识、需要被整体操作的核心实体。例如，一个订单履约流程，订单 很可能就是聚合根。

设计原则：聚合根负责维护其内部对象的业务一致性（不变约束）。

**定义实体与值对象**：

- 实体：有唯一ID，有生命周期。如 订单项(OrderLineItem)。
- 值对象：无ID，通过属性值定义，不可变。如 配送地址(ShippingAddress)、金额(Money)。

**定义领域服务**：

当一个操作或业务逻辑不属于任何一个实体/值对象时，将其放入领域服务。

例如：库存分配服务(StockAllocationService)，它需要协调多个 库存批次(SkuBatch) 实体来完成分配逻辑。

**定义领域事件**：

在流程的关键节点，识别那些"已经发生"的、对其他部分有影响的事实。例如：订单已创建(OrderCreated)、库存已预留(InventoryReserved)。

领域事件是解耦聚合之间、甚至上下文之间交互的强大工具。

### 第五步：分层架构重构

将原有的长流程代码拆解到新的分层架构中：

**应用层 (Application Layer)**

对应原流程的"编排者"。

负责：事务控制、权限校验、调用领域层和基础设施层的能力来协调一个完整的业务用例。

代码表现：一个应用服务方法（如 OrderAppService.fulfillOrder(orderId)），其内部逻辑应该非常"薄"，主要是调用和协调。

**领域层 (Domain Layer)**

承载核心业务逻辑和状态。

包含：聚合根、实体、值对象、领域服务、领域事件。

重要原则：领域层不依赖任何其他层（纯业务逻辑）。

**基础设施层 (Infrastructure Layer)**

提供技术能力实现：如数据库存取(OrderRepository)、消息发送(EventPublisher)、外部API调用(PaymentClient)。

### 第六步：代码拆解与重写

从外向内剥离技术细节：将数据库操作、消息队列、外部API调用等，替换为抽象的接口（在领域层定义），并将其实现移到基础设施层。

从流程中提取领域模型：

将原来散落在流程中的业务逻辑（如校验规则、状态计算）封装到对应的实体方法中。

例如，将 if (order.totalAmount > 0 && order.status == 'PAID') 这样的校验，改为 order.isReadyToShip() 这个实体方法。

应用服务重组：

新的应用服务方法，按顺序调用：

1. 通过资源库(Repository)加载聚合根。
2. 调用聚合根的方法执行操作（触发领域事件）。
3. 调用资源库保存聚合根。
4. 发布领域事件（可选，可通过事件总线或事务监听器）。

引入领域事件进行解耦：

将流程中后续的、非强一致性的步骤，改为由领域事件驱动。例如，订单已创建 事件触发"发送通知"或"更新报表"，这些都不需要在主事务中完成。

---

## 第二部分：函数级重构技巧（七步法）

### 1. 识别业务概念

找出核心实体、值对象、领域服务。

### 2. 提取值对象

将简单类型封装为不可变的值对象（含自校验）。

### 3. 定义实体行为

避免贫血模型，将业务逻辑封装在实体中。

### 4. 剥离技术细节

将数据库、API、事件等技术细节移到应用层/基础设施层。

### 5. 重构复杂流程

拆分为多个领域对象的协作。

### 6. 编写单元测试

为领域对象编写独立测试。

### 7. 迭代精化

持续优化领域模型。

---

## 重构示例对比

### 示例1：订单履约系统（系统级重构）

**重构前（流程式代码）**:

```java
public class OrderService {
    public void fulfillOrder(Long orderId) {
        // 1. 查库，一堆字段
        OrderDO orderDO = orderDao.findById(orderId);
        // 2. 各种业务校验（混杂）
        if (!"PAID".equals(orderDO.getStatus())) {
            throw new RuntimeException("订单未支付");
        }
        // 3. 调用库存中心接口
        InventoryResponse resp = inventoryClient.lockStock(orderDO.getSkuList());
        // 4. 更新订单状态
        orderDO.setStatus("PROCESSING");
        orderDao.update(orderDO);
        // 5. 发送MQ通知物流
        mqClient.send(new OrderReadyEvent(orderId));
        // ... 更多步骤
    }
}
```

**重构后（DDD模式）**:

```java
// === 应用层 ===
@Service
public class OrderAppService {
    @Transactional
    public void fulfillOrder(Long orderId) {
        Order order = orderRepository.findById(orderId);
        // 核心业务逻辑在领域层
        order.fulfill(inventoryService);
        orderRepository.save(order);
        // 事件在事务提交后异步处理
        domainEventPublisher.publish(new OrderFulfillmentStarted(order));
    }
}

// === 领域层 ===
public class Order extends AggregateRoot {
    public void fulfill(InventoryService inventoryService) {
        // 业务规则内聚在实体内部
        if (!this.status.canFulfill()) {
            throw new DomainException("订单当前状态无法履约");
        }
        // 调用领域服务（接口，由基础设施层实现）
        inventoryService.allocateStock(this);
        this.status = Status.PROCESSING;
        // 记录领域事件
        this.registerEvent(new OrderFulfillmentStarted(this));
    }
}
```

### 示例2：风险评估系统（函数级重构）

**原始代码（过程式风格）**:

```python
class RiskCalculator:
    def calculate_asset_risk(self, asset_id):
        # ❌ 问题1：技术细节与业务逻辑混杂
        asset_data = db.query("SELECT * FROM assets WHERE id = %s", asset_id)
        vulnerabilities_data = db.query("SELECT * FROM vulnerabilities WHERE asset_id = %s", asset_id)
        
        # ❌ 问题2：过程式计算，业务规则隐藏在if-else中
        base_score = 0
        for vuln in vulnerabilities:
            if vuln.severity == "critical": severity_score = 10
            elif vuln.severity == "high": severity_score = 7
            # ... 更多if-else
            
            if asset.environment == "production": env_factor = 1.5
            # ... 更多if-else
            
            base_score += severity_score * env_factor * time_factor
        
        # ❌ 问题3：业务规则与技术操作混在一起
        if asset.business_unit == "finance": base_score *= 2.0
        db.execute("UPDATE assets SET risk_score = %s", base_score)
        if base_score > 50: notification_service.send_alert(...)
        
        return base_score
```

**重构步骤**:

#### 步骤1：提取值对象

```python
# ✅ 值对象：封装业务概念，不可变，自校验
@dataclass(frozen=True)
class VulnerabilitySeverity:
    level: str
    
    def __post_init__(self):
        if self.level not in {"critical", "high", "medium", "low"}:
            raise ValueError(f"无效的严重度等级: {self.level}")
    
    @property
    def base_score(self) -> int:
        return {"critical": 10, "high": 7, "medium": 4, "low": 1}[self.level]

@dataclass(frozen=True)
class AssetEnvironment:
    name: str
    
    @property
    def risk_factor(self) -> float:
        return {"production": 1.5, "staging": 1.2, "development": 1.0}[self.name]

@dataclass(frozen=True)
class RiskScore:
    value: float
    
    def is_critical(self) -> bool:
        return self.value > 50
    
    def __add__(self, other):
        return RiskScore(min(100, self.value + other.value))
```

#### 步骤2：丰富实体行为

```python
# ✅ 实体：封装数据和行为，避免贫血模型
class Vulnerability:
    def __init__(self, severity: str, discovered_at: datetime):
        self.severity = VulnerabilitySeverity(severity)
        self.discovered_at = discovered_at
    
    def calculate_risk_contribution(self, environment: AssetEnvironment) -> RiskScore:
        """计算漏洞对风险的贡献值"""
        base = self.severity.base_score
        env_factor = environment.risk_factor
        time_factor = self._calculate_time_decay()
        return RiskScore(base * env_factor * time_factor)
    
    def _calculate_time_decay(self) -> float:
        days_old = (datetime.now() - self.discovered_at).days
        return max(0.5, 1 - (days_old * 0.01))

class Asset:
    def __init__(self, id: str, name: str, environment: str, business_unit: str):
        self.id = id
        self.name = name
        self.environment = AssetEnvironment(environment)
        self.business_unit = business_unit
        self._vulnerabilities: List[Vulnerability] = []
    
    def add_vulnerability(self, vulnerability: Vulnerability):
        self._vulnerabilities.append(vulnerability)
    
    def calculate_risk_score(self) -> RiskScore:
        """计算资产的总风险分数"""
        if not self._vulnerabilities:
            return RiskScore(0)
        
        total_score = RiskScore(0)
        for vuln in self._vulnerabilities:
            total_score += vuln.calculate_risk_contribution(self.environment)
        
        return self._apply_business_unit_adjustment(total_score)
    
    def _apply_business_unit_adjustment(self, score: RiskScore) -> RiskScore:
        factors = {"finance": 2.0, "hr": 1.3, "default": 1.0}
        factor = factors.get(self.business_unit, factors["default"])
        return RiskScore(score.value * factor)
    
    @property
    def has_critical_risk(self) -> bool:
        return self.calculate_risk_score().is_critical()
```

#### 步骤3：创建领域服务

```python
# ✅ 领域服务：协调多个实体，纯业务逻辑
class RiskAssessmentService:
    def __init__(self, vulnerability_repo, asset_repo):
        self.vulnerability_repo = vulnerability_repo
        self.asset_repo = asset_repo
    
    def assess_asset_risk(self, asset_id: str) -> RiskScore:
        """评估资产风险（纯领域逻辑，无技术细节）"""
        asset = self.asset_repo.find_by_id(asset_id)
        vulnerabilities = self.vulnerability_repo.find_by_asset_id(asset_id)
        
        for vuln in vulnerabilities:
            asset.add_vulnerability(vuln)
        
        return asset.calculate_risk_score()
```

#### 步骤4：应用层编排

```python
# ✅ 应用层：编排领域逻辑和技术实现
class AssessAssetRiskUseCase:
    def __init__(self, risk_service, asset_repo, notification_service):
        self.risk_service = risk_service
        self.asset_repo = asset_repo
        self.notification_service = notification_service
    
    def execute(self, asset_id: str) -> dict:
        # 1. 执行领域逻辑
        risk_score = self.risk_service.assess_asset_risk(asset_id)
        
        # 2. 持久化（基础设施层）
        self.asset_repo.update_risk_score(asset_id, risk_score.value)
        
        # 3. 发送通知（基础设施层）
        if risk_score.is_critical():
            self.notification_service.send_critical_alert(asset_id, risk_score.value)
        
        return {"asset_id": asset_id, "risk_score": risk_score.value}
```

#### 步骤5：编写单元测试

```python
# ✅ 领域层单元测试（不依赖外部）
def test_vulnerability_risk_contribution():
    vuln = Vulnerability(severity="high", discovered_at=datetime.now())
    env = AssetEnvironment("production")
    score = vuln.calculate_risk_contribution(env)
    assert 10 < score.value < 11

def test_asset_calculate_risk():
    asset = Asset(id="asset-1", name="数据库", environment="production", business_unit="finance")
    asset.add_vulnerability(Vulnerability("high", datetime.now()))
    risk_score = asset.calculate_risk_score()
    assert risk_score.value > 0
```

---

## 重构效果对比

| 维度           | 重构前                     | 重构后                 |
| -------------- | -------------------------- | ---------------------- |
| **业务表达**   | 隐藏在if-else中            | 显式在对象方法名中     |
| **可测试性**   | 需要完整环境               | 可独立单元测试         |
| **可维护性**   | 修改需通读整个函数         | 修改局部不影响整体     |
| **技术耦合**   | 数据库、配置、通知混在一起 | 纯业务逻辑，无技术细节 |
| **概念清晰度** | 过程式步骤                 | 声明式对象协作         |

---

## 关键重构技巧

1. **提取值对象**：将简单类型封装为不可变的值对象（含自校验）
2. **丰富实体行为**：避免贫血模型，将业务逻辑封装在实体中
3. **创建领域服务**：协调多个实体的复杂业务逻辑
4. **应用层编排**：将技术细节移到应用层，领域层保持纯净
5. **设计模式应用**：
   - 策略模式：将if-else分支转换为多态对象
   - 规格模式：查询条件封装为对象
   - 工厂方法：复杂对象的创建逻辑封装

---

## 关键检查点与最佳实践

- **聚合设计要小**：避免"大聚合"。一个聚合只维护一个紧密相关的对象集合，以提高并发和性能。
- **通用语言无处不在**：类名、方法名、变量名都应使用业务术语，并与团队成员达成共识。
- **基础设施依赖反转**：领域层只定义接口（如 IOrderRepository），基础设施层实现。这保证了领域层的纯粹性。
- **测试驱动**：从重构开始，就为新的领域模型编写单元测试（特别是聚合根的业务规则）。这是验证模型正确性的安全网。
- **迭代进行**：不要试图一次性重写整个巨型流程。选择一个相对独立、价值高的子流程开始试点。

---

## 常见误区

- **贫血模型**：仅仅将原来的数据类改个名字，把业务逻辑仍然放在应用服务中。这没有发挥DDD的核心价值。
- **过度设计**：初期就划分过多的限界上下文和微服务，带来不必要的复杂度。从小核心域开始。
- **技术驱动事件**：领域事件应该是业务意义的，而不是"数据库已保存"、"消息已发送"这类技术事件。

---

## 核心思想

**将"怎么做"的过程式代码，转变为"是什么"的声明式对象网络。**
