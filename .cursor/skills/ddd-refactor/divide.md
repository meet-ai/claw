---
alwaysApply: false
---
##  对复杂模块代码拆分责任子域
### 选择策略
先分层，再模块化：子域结构 → 共享基础设施 → 领域层内部分模块
 注意: 限界上下文的模块是名词， 上下文内部模块拆分是动词
## 模块切分原则

### 核心理念
按"做什么"（职责）而不是"是什么"（聚合）拆分，因为职责是变化的驱动因素。

### 拆分五步法

#### 第1步：识别职责
分析现有代码，识别主要职责：
- **验证类**：validator、checker、inspector
- **计算类**：calculator、pricer、discounter
- **支付类**：payment、billing、settlement
- **通知类**：notifier、messenger、publisher
- **库存类**：inventory、stock、warehouse

**识别技巧**：
- 分析函数组：经常一起修改的函数属于同一职责
- 分析依赖关系：找到经常一起使用的文件组
- 分析变化频率：变化原因相同的代码属于同一职责

#### 第2步：确定拆分粒度
判断是否要拆分的标准：
- 是否有独立的变化原因？
- 代码量是否 > 300行？
- 是否需要独立测试？
- 是否有清晰的输入输出？
- 是否会被多个地方使用？

**满足3个以上就拆分**

#### 第3步：设计目录结构
```
模块名/
├── 职责1/          # 包名=职责名（小写）
│   ├── interfaces/
│   │   ├── provides.go  # 对外提供的服务
│   │   └── needs.go     # 需要的依赖
│   ├── services/        # 服务实现
│   └── models/          # 内部模型（可选）
├── 职责2/
│   └── ...
├── core/           # 共享核心模型（可选）
│   └── model.go
├── app/            # 应用协调层
│   └── service.go
└── api/            # 对外接口层
    └── handler.go
```

**简单情况**：职责包内只有 `provides.go`、`needs.go`、`service.go`
**复杂情况**：职责包内使用 `interfaces/`、`services/`、`models/` 目录
**服务的接口声明**: 放在 interfaces/provides.go 里面,或者 interface.go 

#### 第4步：定义明确契约
每个职责包必须有明确的输入输出契约：

```go
// provides.go：我提供什么
type OrderValidator interface {
    Validate(ctx context.Context, order *core.Order) error
    ValidateItems(ctx context.Context, items []*core.OrderItem) error
}

// needs.go：我需要什么
type OrderRepository interface {
    FindByID(ctx context.Context, id string) (*core.Order, error)
    Save(ctx context.Context, order *core.Order) error
}
```

#### 第5步：建立依赖连接
通过依赖注入连接各个职责，确保依赖方向：`api → app → 领域服务 → core → infrastructure`

### 职责边界确定方法

#### 单一职责原则（SRP）测试
问：这个包是否只有一个变化的理由？
- 例如：validator包只因为"验证规则"变化而变化
- 如果"价格计算"变化也需要改validator包，那就职责不纯

#### 接口隔离原则（ISP）测试
问：这个包的接口是否会被多个客户端以不同方式使用？
- 如果CLI只需要Validate()，Web需要Validate()+ValidateItems()
- 应该拆分成两个接口

#### 变更频率测试
统计git提交历史，经常一起修改的文件属于同一职责

#### 团队分工测试
问：不同的人能否独立开发这个包？如果可以，职责划分清晰

### 常见错误及解决方案

#### 错误1：按数据模型拆分
❌ **错误**：按聚合拆分（order/、order_item/）
✅ **正确**：按职责拆分（validator/、calculator/、payment/）

#### 错误2：拆分过细
❌ **错误**：每个函数一个目录
✅ **正确**：相关功能合并到一个职责包

#### 错误3：职责重叠
❌ **错误**：processor/和handler/都处理订单
✅ **正确**：order_validator/验证订单，order_calculator/计算订单

### 渐进式拆分策略

1. **识别热区**：找到最复杂的文件（文件数>20、单文件>500行）
2. **提取第一个职责**：从最复杂的文件中提取一个职责，确保编译通过
3. **逐步提取其他职责**：每周提取一个职责，保持系统始终可运行
4. **重构接口**：当所有职责都独立后，重构接口，明确契约

### 验收标准

#### 编译时检查
- 所有包都能独立编译
- 没有循环依赖

#### 测试时检查
- 每个包都能独立测试
- Mock依赖容易创建
- 测试运行快

#### 开发时检查
- 添加新功能时，明确应该加在哪个包
- 修改代码时，影响范围小，不会意外破坏其他功能

#### 最终检查清单
- [ ] 每个包是否只有一个主要职责？
- [ ] 是否明确声明了提供什么（provides.go）？
- [ ] 是否明确声明了需要什么（needs.go）？
- [ ] 包之间是否有循环依赖？
- [ ] 每个包是否能独立测试？
- [ ] 新成员是否能快速理解包的作用？
- [ ] 添加新功能时，是否清楚应该放在哪个包？
- [ ] 修改代码时，是否不会意外影响其他包？

### 示例结构

```
order/
├── core/                    # 核心模型，包名ordercore
│   ├── model.go            # Order聚合根、OrderItem实体
│   ├── value.go            # Money、Address值对象
│   ├── repository.go       # OrderRepository接口
│   └── event.go            # OrderCreated、OrderPaid事件
├── validator/              # 验证职责，包名validator
│   ├── interfaces/
│   │   ├── provides.go    # OrderValidator接口
│   │   └── needs.go        # 需要InventoryService
│   ├── services/
│   │   └── order_validator_service.go
│   └── models/
│       └── validation_result.go
├── calculator/             # 计算职责，包名calculator
│   ├── interfaces/
│   │   ├── provides.go    # PriceCalculator接口
│   │   └── needs.go        # 需要DiscountService
│   └── services/
│       └── price_calculator_service.go
├── payment/                # 支付职责，包名payment
│   ├── interfaces/
│   │   ├── provides.go    # PaymentProcessor接口
│   │   └── needs.go        # 需要PaymentGateway
│   └── services/
│       └── payment_service.go
├── notification/           # 通知职责，包名notification
│   ├── interfaces/
│   │   ├── provides.go    # OrderNotifier接口
│   │   └── needs.go        # 需要MessageService
│   └── services/
│       └── notification_service.go
├── app/                    # 应用层，包名orderapp
│   ├── service.go
│   ├── dto.go
│   └── command/
│       ├── create_order_command.go
│       └── pay_order_command.go
└── api/                    # 接口层，包名orderapi
    ├── http.go
    └── handler.go
```

### 处理跨职责代码
- 创建协调者（协调多个职责）
- 使用领域事件（发布事件，各职责响应）

### 聚合完整性
- 一个聚合的所有代码放在同一个包中
- 如果聚合很大：先按职责切分，再在职责包内保持聚合完整性

### 常见职责类 **请务必符合下面这些职责模块**
软件架构中常用的职责动词分类
一、执行类动词（Execute/Action）
动词	职责描述	典型目录名	示例模块
Execute	执行/运行	executor/	执行引擎、任务执行器
Run	运行	runner/	测试运行器、进程运行器
Process	处理	processor/	数据处理器、请求处理器
Handle	处理/处理	handler/	事件处理器、请求处理器
Dispatch	分发	dispatcher/	任务分发器、事件分发器
Invoke	调用	invoker/	服务调用器、函数调用器
二、管理类动词（Manage/Control）
动词	职责描述	典型目录名	示例模块
Manage	管理	manager/	资源管理器、连接管理器
Control	控制	controller/	流程控制器、状态控制器
Orchestrate	编排	orchestrator/	工作流编排器、服务编排器
Coordinate	协调	coordinator/	分布式协调器、进程协调器
Supervise	监督	supervisor/	进程监督器、任务监督器
Govern	治理	governor/	服务治理、配置治理
三、调度类动词（Schedule/Plan）
动词	职责描述	典型目录名	示例模块
Schedule	调度	scheduler/	任务调度器、作业调度器
Plan	规划	planner/	路径规划器、资源规划器
Route	路由	router/	消息路由器、请求路由器
Balance	负载均衡	balancer/	负载均衡器、流量均衡器
Arrange	安排	arranger/	任务安排器、时间安排器
Allocate	分配	allocator/	资源分配器、内存分配器
四、监控类动词（Monitor/Observe）
动词	职责描述	典型目录名	示例模块
Monitor	监控	monitor/	系统监控器、性能监控器
Watch	监视	watcher/	文件监视器、配置监视器
Observe	观察	observer/	状态观察器、指标观察器
Track	跟踪	tracker/	请求跟踪器、用户跟踪器
Trace	追踪	tracer/	调用链追踪器、日志追踪器
Audit	审计	auditor/	安全审计器、操作审计器
五、存储类动词（Store/Persist）
动词	职责描述	典型目录名	示例模块
Store	存储	store/	数据存储器、文件存储器
Save	保存	saver/	配置保存器、状态保存器
Cache	缓存	cache/	内存缓存、分布式缓存
Persist	持久化	persister/	数据持久化器
Archive	归档	archiver/	日志归档器、数据归档器
Backup	备份	backup/	数据库备份、文件备份
六、转换类动词（Transform/Convert）
动词	职责描述	典型目录名	示例模块
Transform	转换	transformer/	数据转换器、格式转换器
Convert	转换	converter/	类型转换器、编码转换器
Map	映射	mapper/	对象映射器、数据映射器
Adapt	适配	adapter/	接口适配器、协议适配器
Translate	翻译	translator/	语言翻译器、协议翻译器
Normalize	规范化	normalizer/	数据规范化器、文本规范化器
七、验证类动词（Validate/Check）
动词	职责描述	典型目录名	示例模块
Validate	验证	validator/	数据验证器、规则验证器
Verify	校验	verifier/	签名校验器、权限校验器
Authenticate	认证	authenticator/	用户认证器、令牌认证器
Authorize	授权	authorizer/	权限授权器、访问授权器
Check	检查	checker/	健康检查器、依赖检查器
Audit	审计	auditor/	安全审计器、合规审计器
go
八、通信类动词（Communicate/Messaging）
动词	职责描述	典型目录名	示例模块
Send	发送	sender/	消息发送器、邮件发送器
Receive	接收	receiver/	消息接收器、数据接收器
Notify	通知	notifier/	事件通知器、状态通知器
Broadcast	广播	broadcaster/	消息广播器、事件广播器
Publish	发布	publisher/	消息发布器、事件发布器
Subscribe	订阅	subscriber/	消息订阅器、事件订阅器
九、计算类动词（Calculate/Analyze）
动词	职责描述	典型目录名	示例模块
Calculate	计算	calculator/	价格计算器、指标计算器
Compute	计算	computer/	数值计算器、分布式计算器
Analyze	分析	analyzer/	日志分析器、性能分析器
Aggregate	聚合	aggregator/	数据聚合器、指标聚合器
Statistics	统计	statistics/	数据统计器、访问统计器
Measure	测量	measure/	性能测量器、指标测量器
十、基础设施类动词（Infrastructure）
动词	职责描述	典型目录名	示例模块
Connect	连接	connector/	数据库连接器、服务连接器
Proxy	代理	proxy/	反向代理、API代理
Load	加载	loader/	配置加载器、模块加载器
Initialize	初始化	initializer/	系统初始化器、上下文初始化器
Configure	配置	configurator/	应用配置器、服务配置器
Bootstrap	引导	bootstrap/	应用引导器、服务引导器

十一、合成类动词（Composite Actions）
动词	职责描述	典型目录名	示例模块
Orchestrate	编排	orchestrator/	工作流编排器
Coordinate	协调	coordinator/	分布式协调器
Compose	组合	composer/	服务组合器、组件组合器
Assemble	组装	assembler/	对象组装器、数据组装器
Integrate	集成	integrator/	系统集成器、服务集成器
Federate	联邦	federator/	身份联邦器、服务联邦器
十二、数据类动词（Data Operations）
动词	职责描述	典型目录名	示例模块
Query	查询	querier/	数据查询器、复杂查询器
Search	搜索	searcher/	全文搜索器、内容搜索器
Filter	过滤	filter/	数据过滤器、内容过滤器
Sort	排序	sorter/	数据排序器、结果排序器
Group	分组	grouper/	数据分组器、结果分组器
Paginate	分页	paginator/	数据分页器、结果分页器