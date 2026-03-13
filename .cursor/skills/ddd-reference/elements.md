---
alwaysApply: false
---
# 领域驱动设计（DDD）实践规则

> 基于美团技术团队 DDD 实践文章整理：https://tech.meituan.com/2017/12/22/ddd-in-practice.html

## 核心目标

通过领域驱动设计解决以下问题：
1. **过度耦合**：模块内聚度低、高耦合，修改影响面大
2. **贫血症和失忆症**：对象只有数据没有行为，业务逻辑散落在 Service 层
3. **设计模型与领域模型不同步**：重构出的设计模型缺乏业务含义

## DDD 核心概念

### 1. 领域模型（Domain Model）

领域模型表达与业务相关的事实，是解决实际问题所抽象出来的概念模型。

**原则**：
- 领域模型应该反映业务语言（Ubiquitous Language）
- 领域模型应该包含业务行为，而不仅仅是数据
- 领域模型应该独立于技术实现

### 2. 战术设计元素

#### 实体（Entity）
- 具有唯一标识的对象
- 标识在整个生命周期中保持不变
- 通过标识判断相等性

#### 值对象（Value Object）
- 没有唯一标识，通过属性值判断相等性
- 不可变（Immutable）
- 可以包含业务逻辑

#### 聚合（Aggregate）
- 一组相关对象的集合，有明确的边界
- 聚合根（Aggregate Root）是唯一的外部访问入口
- 聚合内部保证一致性，聚合之间通过 ID 引用

#### 领域服务（Domain Service）
- 不属于任何实体或值对象的业务逻辑
- 无状态的操作
- 跨聚合的业务逻辑

#### 领域事件（Domain Event）
- 领域内发生的重要业务事件
- 用于解耦和异步处理
- 支持最终一致性

#### 资源库（Repository）
- 封装聚合的持久化逻辑
- 提供类似集合的接口
- 隐藏数据访问细节

#### 防腐层（Anti-Corruption Layer）
- 适配外部上下文
- 转换外部模型到领域模型
- 隔离外部依赖

### 3. 分层架构

```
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
                  ↓
┌─────────────────────────────────────┐
│   Infrastructure Layer（基础设施层） │
│   - 数据持久化                      │
│   - 外部服务适配                    │
│   - 技术实现                        │
└─────────────────────────────────────┘
```

### 4. 限界上下文（Bounded Context）

- 划分业务边界，每个上下文有独立的领域模型
- 上下文之间通过防腐层或共享内核交互
- 上下文映射关系：共享内核、客户-供应商、发布者-订阅者等

## 实践原则

### 1. 避免贫血领域对象

**错误示例（贫血模型）**：
```go
// ❌ 只有数据，没有行为
type AwardPool struct {
    AwardPoolID int
    Awards      []Award
}

func (p *AwardPool) GetAwards() []Award {
    return p.Awards
}
```

**正确示例（充血模型）**：
```go
// ✅ 包含业务行为
type AwardPool struct {
    awardPoolID int
    awards      []Award
}

// 业务行为：选择匹配的奖池
func (p *AwardPool) ChooseAwardPool(ctx DrawLotteryContext) *Award {
    if ctx.MtCityInfo != nil {
        return p.chooseByCity(ctx.MtCityInfo)
    }
    return p.chooseByScore(ctx.GameScore)
}

// 业务行为：匹配城市
func (p *AwardPool) chooseByCity(city *MtCity) *Award {
    for _, award := range p.awards {
        if award.MatchedCity(city.CityID) {
            return &award
        }
    }
    return nil
}
```

### 2. Application 层只负责编排

**职责边界**：
- ✅ 用例编排：调用领域服务完成用例
- ✅ 事务管理：管理事务边界
- ✅ 参数校验：验证输入参数
- ✅ 错误处理：转换和包装错误
- ❌ 不包含业务逻辑：业务逻辑在 Domain 层
- ❌ 不包含技术实现：技术实现在 Infrastructure 层

**示例**：
```go
// ✅ Application 层：用例编排
func (s *LotteryApplicationService) ParticipateLottery(ctx context.Context, lotteryCtx DrawLotteryContext) (*PrizeInfo, error) {
    // 1. 参数校验
    if err := s.validateLoginInfo(lotteryCtx); err != nil {
        return nil, err
    }
    
    // 2. 编排领域服务
    riskToken, err := s.riskService.Acquire(buildRiskReq(lotteryCtx))
    if err != nil {
        return nil, err
    }
    
    conditionResult, err := s.conditionService.CheckLotteryCondition(lotteryCtx.LotteryID, lotteryCtx.UserID)
    if err != nil {
        return nil, err
    }
    
    // 3. 调用领域服务处理业务
    issueResponse, err := s.lotteryService.IssueLottery(lotteryCtx)
    if err != nil {
        return nil, err
    }
    
    return issueResponse.PrizeInfo, nil
}
```

### 3. Domain 层包含业务逻辑

**职责边界**：
- ✅ 核心业务逻辑：业务规则、业务计算
- ✅ 领域模型：实体、值对象、聚合
- ✅ 领域服务：跨聚合的业务逻辑
- ✅ 业务不变式：保证业务规则的一致性
- ❌ 不包含技术实现：数据库、HTTP、消息队列等
- ❌ 不包含外部依赖：外部服务、第三方库

**示例**：
```go
// ✅ Domain 层：业务逻辑
type DrawLottery struct {
    lotteryID     int
    awardPoolList []AwardPool
}

// 业务行为：选择奖池
func (d *DrawLottery) ChooseAwardPool(ctx DrawLotteryContext) *AwardPool {
    if ctx.MtCityInfo != nil {
        return d.chooseAwardPoolByCity(ctx.MtCityInfo)
    }
    return d.chooseAwardPoolByScore(ctx.GameScore)
}

// 业务规则：按城市匹配
func (d *DrawLottery) chooseAwardPoolByCity(city *MtCity) *AwardPool {
    for _, pool := range d.awardPoolList {
        if pool.MatchedCity(city.CityID) {
            return &pool
        }
    }
    return nil
}
```

### 4. Infrastructure 层实现技术细节

**职责边界**：
- ✅ 数据持久化：数据库访问、ORM 映射
- ✅ 外部服务适配：HTTP 客户端、消息队列
- ✅ 技术实现：缓存、日志、监控
- ✅ 依赖注入：DI 容器配置
- ❌ 不包含业务逻辑：业务规则在 Domain 层

### 5. 限界上下文划分

**划分原则**：
- 按业务能力划分：每个上下文对应一个业务能力
- 上下文边界清晰：模型独立，不共享
- 上下文映射：明确上下文之间的关系

**示例（抽奖系统）**：
- **抽奖上下文**：抽奖业务逻辑、奖池管理
- **活动准入上下文**：活动条件检查、用户资格验证
- **风控上下文**：风险控制、频率限制
- **计数上下文**：抽奖次数统计
- **库存上下文**：奖品库存管理

## 代码组织规范

### 目录结构

```
internal/
├── domain/                    # 领域层
│   └── {bounded-context}/     # 限界上下文
│       ├── aggregate/         # 聚合
│       ├── entity/            # 实体
│       ├── valobj/             # 值对象
│       ├── service/            # 领域服务
│       ├── event/              # 领域事件
│       └── repository/         # 资源库接口
│
├── application/               # 应用层
│   └── {bounded-context}/     # 限界上下文
│       ├── service/            # 应用服务
│       └── cases/             # 用例
│
└── infrastructure/            # 基础设施层
    ├── repository/            # 资源库实现
    ├── external/              # 外部服务适配
    └── di/                    # 依赖注入
```

### 命名规范

- **聚合根**：使用业务名词，如 `DrawLottery`、`Order`
- **实体**：使用业务名词，如 `Award`、`UserLotteryLog`
- **值对象**：使用业务名词，如 `AwardPool`、`DrawLotteryContext`
- **领域服务**：使用 `{Domain}Service`，如 `LotteryService`
- **应用服务**：使用 `{Domain}ApplicationService`，如 `LotteryApplicationService`
- **资源库接口**：使用 `{Aggregate}Repository`，如 `DrawLotteryRepository`

## 检查清单

### Domain 层检查
- [ ] 领域对象是否包含业务行为？
- [ ] 是否避免了贫血领域对象？
- [ ] 业务逻辑是否在 Domain 层？
- [ ] 是否没有外部依赖？
- [ ] 是否便于单元测试？

### Application 层检查
- [ ] 是否只负责用例编排？
- [ ] 是否没有业务逻辑实现？
- [ ] 是否没有技术实现细节？
- [ ] 是否通过接口依赖 Domain 层？

### Infrastructure 层检查
- [ ] 是否实现了 Domain 层接口？
- [ ] 是否包含所有技术实现？
- [ ] 是否没有业务逻辑？
- [ ] 是否便于替换实现？

### 限界上下文检查
- [ ] 上下文边界是否清晰？
- [ ] 上下文之间是否通过防腐层交互？
- [ ] 上下文映射关系是否明确？

## 参考资源

- [美团 DDD 实践文章](https://tech.meituan.com/2017/12/22/ddd-in-practice.html)
- Eric Evans. 领域驱动设计. 人民邮电出版社，2016
- Vaughn Vernon. 实现领域驱动设计. 电子工业出版社，2014
