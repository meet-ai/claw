---
alwaysApply: false
---
# DDD 实践步骤指南

> 基于美团技术团队 DDD 实践文章整理  
> - [2017年文章：DDD 在互联网业务开发中的实践](https://tech.meituan.com/2017/12/22/ddd-in-practice.html)
> - [2024年文章：DDD 在 B 端营销系统的实践](https://tech.meituan.com/2024/05/27/ddd-in-business.html)

## 实践流程

```
业务需求
  ↓
【战略设计】
  1. 确定用例（业务玩法）
  2. 统一语言（抽取概念）
  3. 划分边界（限界上下文）
  ↓
【战术设计】
  4. 概念模型 → 代码模型
     - 实体、值对象、聚合
     - 领域服务、领域事件
     - 资源库、防腐层
  ↓
【代码架构】
  5. 分层架构实现
     - Domain 层（领域层）
     - Application 层（应用层）
     - Infrastructure 层（基础设施层）
  ↓
系统实现
```

## 四层模型映射

```
功能模型（用例）
  ↓ 抽取概念、统一语言
概念模型（统一语言）
  ↓ 映射为类
代码模型（类模型）
  ↓ 持久化设计
数据模型（表结构）
```

**⚠️ 两个陷阱**：
1. ❌ 看到功能模型后，直接设计数据模型（CRUD boy）
2. ❌ 看到功能模型后，直接考虑操作数据的流程（事务脚本陷阱）

## 第一步：理解业务复杂性

### 软件系统复杂性的三个方面

1. **隐晦（Obscurity）**
   - 抽象层面的隐晦：每个人都有自己特定的视角
   - 实现层面的隐晦：代码与现实世界的业务概念脱节

2. **耦合（Coupling）**
   - 代码层面的耦合：扩大了修改范围
   - 模块层面的耦合：需要跨模块/服务交互
   - 系统层面的耦合：需要跨团队协作

3. **变化（Change）**
   - 需求变化：不同的用户需求不一样，业务发展阶段需求在不断变化
   - 系统调整：系统功能要随着业务需求的变化不断调整

### DDD 如何解决复杂性

- ✅ **解决隐晦**：通过统一语言和领域模型，让代码反映业务概念
- ✅ **解决耦合**：通过限界上下文和分层架构，降低模块间耦合
- ✅ **应对变化**：通过领域模型和抽象，让系统更容易适应变化

### 领域的三部分

**领域 = 涉众域 + 问题域 + 解决方案域**

- **涉众域**：领域里有用户（运营、销售、商户等）
- **问题域**：用户要实现某种业务价值，解决某些痛点或实现某种诉求
- **解决方案域**：面对业务价值、痛点和诉求，有对应的解决方案

## 第二步：战略设计

### 2.1 确定用例（业务玩法）

**方法选择**：
1. **用例图**：最简单直观的表达用户与系统的交互
2. **用户故事**：Who、What、Why 三个维度（敏捷开发模式）
3. **交互原型**：直观展示用户操作流程（但可能忽略业务底层逻辑）
4. **事件风暴（Event Storming）**：关注业务的底层逻辑
   - **特点**：协作工作坊技术，通过团队协作快速探索和理解领域模型
   - **适用场景**：大型而复杂的业务分析（1000人日以上的项目）
   - **关键点**：围绕关键领域事件串联整个业务场景的生命周期，通过发散去收集，通过收敛去提炼
   - **注意事项**：事件风暴是比较"重"的方法，中小型项目可能过度设计

**实践步骤**：
1. 识别所有用户角色
2. 识别每个角色的用例
3. 绘制用例图或编写用户故事
4. 迭代完善（起初可能不完整，需要多次迭代）

**事件风暴语法**（如使用）：
- 用户角色：使用人物标签或角色名字（如"客户"、"管理员"）
- 业务事件：使用动词描述（如"创建订单"、"审核申请"）
- 领域概念：标记关键业务概念（如"订单"、"产品"、"支付"）
- 便利贴：不同颜色表示不同类型（黄色=业务活动，蓝色=抽象过程，粉色=问题）
- 关系箭头：表示事件之间的先后顺序、依赖关系

### 2.2 统一语言（抽取概念）

**⚠️ 重要原则**：
- **统一语言是设计的一部分**：在聊需求的那一刻，设计就开始了
- **没有统一语言就不会有概念模型**：没有概念模型就不可能有靠谱的代码模型
- **拿到需求后就开始设计代码模型是不靠谱的**
- **领域建模的目的**：提炼业务知识，形成统一语言，沉淀领域模型

**实践步骤**：

1. **抽取概念**：从用例中识别所有业务概念
   - 名词：活动、权益、人群、规则等
   - 动词：创建、配置、发放、参与等

2. **甄别概念**：
   - 去重：合并相同含义的概念
   - 去歧义：明确概念的准确含义
   - 统一命名：确保团队使用相同的术语

3. **建立概念模型**：
   - 概念之间的关系
   - 概念的属性
   - 概念的行为

**概念模型 vs 领域模型**：
- **概念模型**：高层次的抽象模型，独立于具体实现，只表述核心概念和关系，不表述细节
- **领域模型**：在概念模型基础上进行具体实现，表述核心概念和关系，还能表达非核心实体关系，指导技术实现
- **关系**：概念模型 → 领域模型 → 代码模型

### 2.3 划分边界（限界上下文）

**战略方法论核心概念**：

1. **领域（Domain）**：业务问题的特定领域范围，涉及特定业务的规则、概念、业务流程等

2. **子域（Subdomain）**：在一个大的领域中划分出的相对独立的子领域，代表独立的业务领域

3. **通用域（Generic Domain）**：与特定业务领域无关的通用功能，被多个子域共享和复用

4. **支撑域（Supporting Domain）**：与核心业务实现和发展密切相关的非业务功能
   - **区分标准**：支撑域是由外域提供的能力，通用域是本域提供

5. **限界上下文（Bounded Context）**：明确定义了特定业务领域所围绕的边界
   - 包含领域模型、业务规则、领域服务和持久化逻辑
   - 不同上下文之间相互隔离，但通过明确定义的接口通信

**实践步骤**：

1. **识别业务能力**：每个业务能力对应一个限界上下文

2. **识别上下文边界**：
   - 上下文内的模型是独立的
   - 上下文之间通过明确的接口交互

3. **上下文映射**：
   - **共享内核**：两个上下文共享部分模型
   - **客户-供应商**：一个上下文依赖另一个上下文
   - **发布者-订阅者**：通过事件进行异步交互
   - **防腐层**：适配外部上下文

**检查清单**：
- [ ] 每个上下文是否有明确的职责？
- [ ] 上下文边界是否清晰？
- [ ] 上下文之间的交互关系是否明确？
- [ ] 是否有上下文映射图？

## 第三步：战术设计

### 3.1 概念模型 → 代码模型

**建模流程**：
```
业务流程梳理
  ↓
概念模型（高层次抽象，核心概念和关系）
  ↓
领域模型（具体实现，包含非核心实体关系，指导技术实现）
  ↓
代码模型（类模型）
```

**领域建模交付物**：
- 领域模型：包含领域对象、属性、关系、行为、边界范围等
- 用例图：明确系统的功能
- 数据模型：描述系统的数据结构和关系
- 状态图：描述系统各个状态及其转移条件
- 活动图：描述系统流程中的各个活动及其关系
- 序列图：描述系统中各个对象之间的交互过程和消息传递序列
- 架构模型：包含系统的物理和逻辑结构

**⚠️ 重要提醒**：
- 领域建模的优秀与否，直接决定着本次设计的成败
- 好的领域建模，前提一定是深刻理解完业务的
- 领域建模，是基于现实，但不完全等价于现实
- 一旦发生建模边界不清晰、实体划分错乱、核心属性没有遵守开闭原则等问题，虽然当下可以正常交付业务，但对于整个项目的后续发展可以说是灾难性的

**实践步骤**：

#### 步骤1：识别实体（Entity）
- **特征**：有唯一标识，有生命周期，有自己的行为和状态
- **识别方法**：业务中需要追踪的对象
- **定义**：代表领域中具有唯一身份和生命周期的对象，实体有自己的行为和状态，并通过标识属性进行唯一标识

```go
// 实体：营销活动
type Campaign struct {
    campaignID   int       // 唯一标识
    campaignName string
    startTime    time.Time
    endTime      time.Time
    status       CampaignStatus
}

// 业务行为：判断活动是否有效
func (c *Campaign) IsValid() bool {
    now := time.Now()
    return c.status == CampaignStatusActive && 
           now.After(c.startTime) && 
           now.Before(c.endTime)
}
```

#### 步骤2：识别值对象（Value Object）
- **特征**：没有唯一标识，通过属性值判断相等，不可变
- **识别方法**：业务中不需要追踪，但需要表达业务含义的对象

```go
// 值对象：活动规则
type CampaignRule struct {
    ruleType    RuleType
    ruleValue   string
    conditions  []Condition
}

// 业务行为：检查规则是否匹配
func (r *CampaignRule) Matches(context RuleContext) bool {
    // 业务逻辑
    return true
}
```

#### 步骤3：识别聚合（Aggregate）
- **特征**：一组相关对象的集合，有明确的边界
- **识别方法**：需要保证一致性的对象集合
- **定义**：一组相关对象的集合，由一个根实体（Aggregate Root）作为集合的入口点，聚合定义了一致性边界，通过聚合根管理其内部对象的生命周期和完整性

#### 步骤3.1：识别聚合根（Aggregate Root）
- **特征**：聚合的根实体，是一组相关对象的入口点
- **定义**：聚合根是聚合的根实体，它是一组相关对象的入口点，管理着聚合内其他对象的生命周期和完整性。聚合根通过封装聚合内部的对象，并定义了聚合的一致性边界，确保聚合内的对象之间的关系和约束得到维护。外部对象只能通过聚合根来访问和操作聚合内的对象，从而保证了聚合的完整性和一致性。

```go
// 聚合根：营销活动聚合
type Campaign struct {
    campaignID   int
    campaignName string
    rules        []CampaignRule  // 聚合内部对象
    benefits     []Benefit       // 聚合内部对象
}

// 业务行为：添加权益（维护聚合一致性）
func (c *Campaign) AddBenefit(benefit Benefit) error {
    // 检查业务规则
    if !c.IsValid() {
        return fmt.Errorf("活动已失效，无法添加权益")
    }
    
    // 维护聚合一致性
    c.benefits = append(c.benefits, benefit)
    return nil
}
```

#### 步骤4：识别领域服务（Domain Service）
- **特征**：不属于任何实体或值对象的业务逻辑
- **识别方法**：跨聚合的业务逻辑，无状态的操作
- **定义**：代表领域中的一些操作或业务逻辑，它不属于特定的实体或值对象，而是为解决特定领域问题提供通用的服务

```go
// 领域服务：活动匹配服务
type CampaignMatchingService interface {
    // 匹配活动（跨聚合业务逻辑）
    MatchCampaigns(user User, context MatchingContext) ([]Campaign, error)
}
```

#### 步骤5：识别资源库（Repository）
- **特征**：封装聚合的持久化逻辑
- **识别方法**：需要持久化的聚合

```go
// 资源库接口（Domain 层）
type CampaignRepository interface {
    Save(ctx context.Context, campaign *Campaign) error
    FindByID(ctx context.Context, campaignID int) (*Campaign, error)
    FindByStatus(ctx context.Context, status CampaignStatus) ([]*Campaign, error)
}

// 资源库实现（Infrastructure 层）
type CampaignRepositoryImpl struct {
    db *sql.DB
}

func (r *CampaignRepositoryImpl) Save(ctx context.Context, campaign *Campaign) error {
    // 技术实现：数据库操作
    // ...
}
```

#### 步骤6：识别防腐层（Anti-Corruption Layer）
- **特征**：适配外部上下文
- **识别方法**：需要与外部系统交互的地方

#### 步骤7：识别领域事件（Domain Event）
- **特征**：代表领域中的发生的重要事件
- **定义**：代表领域中的发生的重要事件，可以用于通知其他领域对象或跨限界上下文进行解耦和协作

```go
// 防腐层：外部用户服务适配
type UserServiceAdapter struct {
    userServiceClient UserServiceClient
}

// 转换外部模型到领域模型
func (a *UserServiceAdapter) GetUser(userID int) (*User, error) {
    // 调用外部服务
    userDTO, err := a.userServiceClient.GetUser(userID)
    if err != nil {
        return nil, err
    }
    
    // 转换为领域模型
    return &User{
        UserID:   userDTO.ID,
        UserName: userDTO.Name,
    }, nil
}
```

### 3.2 避免贫血领域对象

**原则**：领域对象应该包含业务行为，而不仅仅是数据。

**模型类型对比**：

1. **贫血模型（Anemic Model）**：
   - 领域对象只具有数据属性，缺乏相关的行为逻辑
   - 业务逻辑主要存在于服务层或其它外部对象中
   - 领域对象仅被视为被动的数据容器
   - **DDD 中认为是反模式**

2. **失血模型（Bloodless Model）**：
   - 和贫血模型相似，领域对象缺少业务逻辑和领域行为
   - 数据和行为的重要部分都被丢失

3. **充血模型（Rich Model）**：
   - 在领域对象中充分体现了业务逻辑和行为
   - 积极地包含了数据和相关的行为逻辑
   - **DDD 中推崇的设计模式**

4. **涨血模型（Bleeding Model）**：
   - 在充血模型基础上，进一步将领域对象的状态和行为扩展到前沿技术
   - 有些理念中，涨血模型添加了持久层的行为

**实践建议：混合模型（贫血+充血）**：
- **标准**：涉及到持久层和复杂行为都下放到服务层，简单行为放到实体模型中
- **好处**：随着业务扩展，实体和服务职责清晰，避免实体过于臃肿
- **原则**：不论哪种模型，都没有绝对的好坏，能够很好地定义出设计标准，基于自己的理解设计出符合业务扩展的实体和服务就是好的模型

**错误示例**：
```go
// ❌ 贫血模型
type Campaign struct {
    CampaignID   int
    CampaignName string
    Status       string
}

func (c *Campaign) GetStatus() string {
    return c.Status
}
```

**正确示例**：
```go
// ✅ 充血模型（或混合模型）
type Campaign struct {
    campaignID   int
    campaignName string
    status       CampaignStatus
    startTime    time.Time
    endTime      time.Time
}

// 业务行为：判断活动是否有效（简单行为，放在实体中）
func (c *Campaign) IsValid() bool {
    now := time.Now()
    return c.status == CampaignStatusActive && 
           now.After(c.startTime) && 
           now.Before(c.endTime)
}

// 业务行为：激活活动（简单行为，放在实体中）
func (c *Campaign) Activate() error {
    if c.status != CampaignStatusDraft {
        return fmt.Errorf("只有草稿状态的活动才能激活")
    }
    c.status = CampaignStatusActive
    return nil
}

// 复杂行为或涉及持久层的操作，放在领域服务中
```

## 第四步：代码架构

### 4.1 分层架构

**核心原则**：无论是六边形架构、整洁架构还是洋葱架构，本质上都是围绕着领域模型展开。

```
┌─────────────────────────────────────┐
│   User Interface（用户接口层）        │
│   - REST API                         │
│   - GraphQL                          │
│   - CLI                              │
└─────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────┐
│   Application Layer（应用层）        │
│   - 用例编排                        │
│   - 事务边界                        │
│   - 参数校验                        │
└─────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────┐
│   Domain Layer（领域层）            │
│   - 实体、值对象、聚合              │
│   - 领域服务                        │
│   - 领域事件                        │
│   - 业务规则                        │
└─────────────────────────────────────┘
                  ↑
┌─────────────────────────────────────┐
│   Infrastructure Layer（基础设施层） │
│   - 数据持久化                      │
│   - 外部服务适配                    │
│   - 消息队列                        │
│   - 缓存                            │
└─────────────────────────────────────┘
```

### 4.2 目录结构

```
internal/
├── domain/                    # 领域层
│   └── {bounded-context}/      # 限界上下文
│       ├── aggregate/          # 聚合
│       ├── entity/             # 实体
│       ├── valobj/             # 值对象
│       ├── service/             # 领域服务
│       ├── event/               # 领域事件
│       └── repository/         # 资源库接口
│
├── application/                # 应用层
│   └── {bounded-context}/      # 限界上下文
│       ├── service/             # 应用服务
│       └── cases/              # 用例
│
└── infrastructure/              # 基础设施层
    ├── repository/             # 资源库实现
    ├── external/               # 外部服务适配
    └── di/                     # 依赖注入
```

### 4.3 Application 层实现

**职责**：用例编排，不包含业务逻辑。

```go
// Application 层：用例编排
type CampaignApplicationService struct {
    campaignService   domain.CampaignService
    benefitService    domain.BenefitService
    userService       domain.UserService
}

// 用例：创建营销活动
func (s *CampaignApplicationService) CreateCampaign(ctx context.Context, req CreateCampaignRequest) (*Campaign, error) {
    // 1. 参数校验
    if err := s.validateRequest(req); err != nil {
        return nil, err
    }
    
    // 2. 编排领域服务
    campaign, err := s.campaignService.CreateCampaign(ctx, req.CampaignName, req.StartTime, req.EndTime)
    if err != nil {
        return nil, fmt.Errorf("创建活动失败: %w", err)
    }
    
    // 3. 配置权益
    for _, benefitReq := range req.Benefits {
        benefit, err := s.benefitService.CreateBenefit(ctx, benefitReq)
        if err != nil {
            return nil, fmt.Errorf("创建权益失败: %w", err)
        }
        if err := campaign.AddBenefit(benefit); err != nil {
            return nil, fmt.Errorf("添加权益失败: %w", err)
        }
    }
    
    // 4. 保存
    if err := s.campaignRepository.Save(ctx, campaign); err != nil {
        return nil, fmt.Errorf("保存活动失败: %w", err)
    }
    
    return campaign, nil
}
```

### 4.4 Domain 层实现

**职责**：核心业务逻辑，无外部依赖。

```go
// Domain 层：业务逻辑
type Campaign struct {
    campaignID   int
    campaignName string
    status       CampaignStatus
    startTime    time.Time
    endTime      time.Time
    benefits     []Benefit
}

// 业务行为：添加权益
func (c *Campaign) AddBenefit(benefit Benefit) error {
    // 业务规则：只有有效活动才能添加权益
    if !c.IsValid() {
        return fmt.Errorf("活动已失效，无法添加权益")
    }
    
    // 业务规则：权益不能重复
    for _, b := range c.benefits {
        if b.BenefitID == benefit.BenefitID {
            return fmt.Errorf("权益已存在")
        }
    }
    
    // 维护聚合一致性
    c.benefits = append(c.benefits, benefit)
    return nil
}
```

### 4.5 Infrastructure 层实现

**职责**：技术实现，实现 Domain 层接口。

```go
// Infrastructure 层：技术实现
type CampaignRepositoryImpl struct {
    db *sql.DB
}

func (r *CampaignRepositoryImpl) Save(ctx context.Context, campaign *Campaign) error {
    // 技术实现：数据库操作
    query := `INSERT INTO campaigns (campaign_id, campaign_name, status, start_time, end_time) 
              VALUES ($1, $2, $3, $4, $5)`
    _, err := r.db.ExecContext(ctx, query, 
        campaign.CampaignID(),
        campaign.CampaignName(),
        campaign.Status(),
        campaign.StartTime(),
        campaign.EndTime(),
    )
    return err
}
```

## 检查清单

### 战略设计检查
- [ ] 是否确定了所有用例？
- [ ] 是否建立了统一语言？
- [ ] 是否划分了限界上下文？
- [ ] 是否明确了上下文映射关系？

### 战术设计检查
- [ ] 是否识别了所有实体？
- [ ] 是否识别了所有值对象？
- [ ] 是否识别了所有聚合？
- [ ] 是否避免了贫血领域对象？
- [ ] 是否识别了领域服务？
- [ ] 是否设计了资源库接口？

### 代码架构检查
- [ ] 是否实现了分层架构？
- [ ] Application 层是否只负责编排？
- [ ] Domain 层是否包含业务逻辑？
- [ ] Infrastructure 层是否实现了 Domain 层接口？
- [ ] 是否避免了跨层依赖？

### 四层模型检查
- [ ] 是否完成了功能模型？
- [ ] 是否完成了概念模型？
- [ ] 是否完成了代码模型？
- [ ] 是否完成了数据模型？
- [ ] 是否避免了跳过概念模型？

## 领域建模方法

### 方法1：四色建模（Color Modeling）

**来源**：Peter Coad 在《Java Modeling In Color With UML》中提出

**目的**：通过使用颜色来帮助开发者更清晰地理解和传达模型的结构和关系

**四色原型**：

1. **MI（Moment-Interval，时标原型）**：浅红色
   - 表示事物在某个时刻或某一段时间内发生的
   - 如：销售订单、收款记录、用户原声、预警单、协同单
   - **特点**：一般是运行态的实体，通常是聚合根

2. **PPT（Part-Place-Thing，人/事/物原型）**：浅绿色
   - 表示参与扮演不同角色的人或事物
   - 如：商品、账户、店铺、数据渠道、分析视图、问题标签模板
   - **特点**：一般是配置态或维度相关实体

3. **ROLE（Role，角色原型）**：浅黄色
   - 抽象了一种参与方式，由人或组织机构、地点或物品来承担
   - 如：客户、商家、财务组织、系统、运营管理员、分析师

4. **DESC（Description，描述原型）**：浅蓝色
   - 对上述颜色表示的内容进行解释
   - 用于分类或者描述建模过程中产生的数据、事件或者活动

**四色建模逻辑**：
> 一个什么样的人或物品以某种角色在某个时刻或某段时间内参与某个活动
> - "什么样的" = DESC（描述原型）
> - "人或物品" = PPT（人/事/物原型）
> - "角色" = ROLE（角色原型）
> - "某个时刻或某个时间段内的某个活动" = MI（时标原型）

**建模流程**：
1. 建立时标原型：寻找需要追溯的事件，根据追溯事件寻找足迹
2. 建立PPT原型：丰富模型，寻找时标原型周围的人/事/物
3. 建立角色原型：进一步从中抽象出可以参与到不同流程中去的角色
4. 建立描述原型：把一些信息用描述对象补足

**注意事项**：
- 四色建模并非 DDD 的核心概念或原则，它更多地是作为一种模型建立和可视化的辅助工具
- DDD 更关注于如何基于通用语言、领域模型和限界上下文等概念进行软件系统的设计与开发

### 方法2：事件风暴（Event Storming）

**来源**：Alberto Brandolini 于 2013 年提出

**特点**：
- 协作工作坊技术，用于快速探索、理解和设计领域模型
- 通过团队协作的方式，以用户的视角来讨论和探索整个业务流程
- 高度可视化，能够促进团队之间的沟通和共享知识

**适用场景**：
- 大型而复杂的业务分析（1000人日以上的项目）
- 中小型项目可能过度设计

**关键点**：
- 围绕关键领域事件串联整个业务场景的生命周期
- 通过发散去收集，通过收敛去提炼
- 主持人的综合能力很重要，尤其在最后的收敛上

**注意事项**：
- 事件风暴并非一种正式的建模方法，而是一种协作工作坊技术
- 可以结合其他建模方法（如领域驱动设计）和工具（如UML、流程图等）来进一步详细和完善领域模型

## 常见误区

### 误区1：深陷 DDD 概念体系
**问题**：在代码里生搬硬套 DDD 概念，掰扯概念之间的细微差异。  
**解决**：DDD 的精髓在于从业务出发，灵活取舍。**不拘于形式**，只要能够表达清楚核心的实体和关系、清晰的边界和合理的扩展性即是好的领域设计。

### 误区2：跳过概念模型
**问题**：看到功能模型后，直接设计数据模型或代码模型。  
**解决**：必须完成概念模型（统一语言），从概念模型映射到代码模型。

### 误区3：试图通过设计获得领域模型
**问题**：试图通过设计来获得领域模型。  
**解决**：领域模型是从业务中抽象出来的，最重要的是理解业务。**业务不吃透，不聊技术**。

### 误区4：领域模型一成不变
**问题**：认为领域模型建立后就不能改变。  
**解决**：领域模型是持续迭代的过程，需要适应业务变化。

### 误区5：过度使用 DDD
**问题**：所有项目都使用 DDD。  
**解决**：DDD 有适用场景，逻辑相对简单的业务和产品（如小型公司的内部OA系统），用传统的 MVC 架构会更适合。非业务形态产品和应用（如 bigdata）并不适合，因为 DDD 最关键的一部分就是业务领域的抽象和包装，它解决的是复杂业务问题。

## 核心原则

1. **从业务出发**：理解业务，抽象业务领域知识
2. **统一语言**：在聊需求的那一刻，设计就开始了
3. **持续迭代**：领域模型是持续迭代的过程
4. **团队协作**：DDD 是团队工作，需要技术和业务共同参与
5. **灵活取舍**：不要生搬硬套 DDD 概念，根据实际情况灵活取舍
6. **不拘于形式**：能够很好地定义出设计标准，基于自己的理解设计出符合业务扩展的实体和服务就是好的模型
7. **业务优先**：业务不吃透，不聊技术。合格的领域专家一定是半个业务专家

## DDD 适用场景

### ✅ 适合使用 DDD 的场景

1. **复杂业务系统**：业务逻辑复杂，需要清晰的领域模型
2. **业务变化频繁**：需要灵活应对业务变化
3. **多团队协作**：需要清晰的边界和统一语言
4. **业务知识沉淀**：需要沉淀和复用领域能力

### ❌ 不适合使用 DDD 的场景

1. **简单业务系统**：逻辑相对简单的业务和产品（如小型公司的内部OA系统），用传统的 MVC 架构会更适合
2. **非业务形态产品**：如 bigdata 等专注于数据层的交互和适配，并无强业务语义类诉求的应用
3. **技术导向系统**：DDD 最关键的一部分就是业务领域的抽象和包装，它解决的是复杂业务问题，而非技术问题

## 参考资源

- [美团 DDD 实践（2017）](https://tech.meituan.com/2017/12/22/ddd-in-practice.html)
- [美团 DDD 实践（2024）](https://tech.meituan.com/2024/05/27/ddd-in-business.html)
- [一文搞懂DDD的12个核心概念与2大建模方法](https://www.woshipm.com/share/6058576.html)
- 《DDD 实战课》 欧创新
- 《领域驱动设计》 Eric Evans
- 《实现领域驱动设计》 Vaughn Vernon
- 《Java Modeling In Color With UML》 Peter Coad（四色建模）
