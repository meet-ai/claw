---
alwaysApply: false
---
美化DDD中的命名，核心是让代码成为业务语言的直接映射，追求清晰、一致、富有表现力。以下是一套从变量到文件的分层命名美化指南。

📝 变量与参数命名：反映领域模型
这类命名应让人一眼看出它在领域模型中扮演的角色。

类型	美化原则	示例（差 → 优）
实体/聚合根	使用业务术语，通常无需后缀如Model, DO。明确其身份标识。	var o OrderModel → var order Order
var u UserEntity → var user User
值对象	命名应体现其值的特性和业务含义，强调不可变性。	var addr AddressVO → var shippingAddress Address
var price float64 → var totalAmount Money
领域事件	使用过去时态的名词短语，表明“已发生的事实”。	var e OrderCreateEvent → var orderPlaced OrderPlaced
命令/查询对象	使用动词+名词+Command/Query，清晰表达意图。	var req CreateOrderReq → var cmd PlaceOrderCommand
var q GetOrderQ → var query GetOrderByIdQuery
仓储/集合	使用业务复数名词，避免通用后缀如Manager, Util。	var orderRepo OrderRepository (好)
var userList []User → var users []User 或 var userCollection UserCollection
🎯 函数与方法命名：表达业务意图与行为
命名应回答“做什么”而非“怎么做”。

场景	美化原则	示例（差 → 优）
应用服务方法	直接对应用例，格式：动词+名词。描述完整的用户意图。	func ProcessOrder() → func PlaceOrder()
func HandlePayment() → func ConfirmPayment()
领域对象行为
(实体/聚合根)	使用业务动词，体现对象自身的责任。偏向命令式。	order.SetStatus(“paid”) → order.ConfirmPayment()
cart.AddItem(item) (好)
领域服务方法	描述一个过程或操作，该操作涉及多个领域对象。	func Calculate(order, coupon) → func CalculateDiscountedPrice(order, coupon)
验证/判断方法	使用Is， Can， Has， Validate等开头，返回布尔值或错误。	func CheckOrder(order) → func CanOrderBeCancelled(order)
func Validate(order) → func ValidateOrderForPayment(order)
工厂/构建方法	使用New， Create， Build， 或更具业务语义的Register， Schedule等。	func MakeOrder() → func NewDraftOrder(customer)
User{}.New() → func RegisterUser(command)
📁 文件与目录命名：体现架构与边界
命名应反映限界上下文和分层架构，保持全栈一致性。

类型	美化原则	示例（差 → 优）
限界上下文目录
(模块根目录)	使用核心领域子域名，简洁明确。	project/order_management/ → project/order/
project/user_center/ → project/identity/
分层目录	使用标准分层名，保持各上下文一致。	order/
├── application/ (好：清晰分层)
├── domain/
└── infrastructure/
领域模型文件	以核心领域概念直接命名。	domain/order_entity.go → domain/order.go (包含聚合根)
domain/value_object_money.go → domain/money.go
应用层文件	以“服务”或“用例”为中心命名。	application/order_app_service.go → application/order_service.go
application/commands/create_order_cmd.go → application/command/place_order.go
接口定义文件	直接以角色接口命名。	domain/repository_interface.go → domain/order_repository.go
service/payment_service_interface.go → domain/payment_gateway.go (体现其抽象)
基础设施实现文件	以“实现方式+接口”命名，体现实质。	infra/order_repo.go → infrastructure/persistence/order_repository_mysql.go
adapter/email.go → infrastructure/notification/email_sender_smtp.go
💎 统一的美化核心原则
使用统一语言：命名必须来自与领域专家共同确定的词汇表。代码中的Order、Place、BacklogItem等词，必须与业务讨论中的用词完全一致。

消除歧义：如果同一个词在不同上下文有不同含义，通过命名或模块区分。例如，accounting.Invoice（财务发票） vs. logistics.ShippingLabel（物流面单）。

意图优于实现：CalculateTotalAmount() 远比 LoopThroughItemsAndSum() 要好。隐藏技术细节，突出业务目的。

保持一致性：整个项目、团队，甚至公司，对同一概念应使用相同的命名。例如，一旦决定用 CancelOrder，就不要在别处出现 AbortOrder 或 TerminateOrder。

🔍 命名自检清单
写出一个名字后，可以问自己：

✅ 领域专家能看懂吗？ 他们能否不假思索地理解这个名字的含义？

✅ 是否避免了技术术语？ 是否去掉了 Manager、Processor、Util、Helper、Impl 这类空洞的词汇？

✅ 是否足够具体？ HandleData 是糟糕的，ValidateCustomerEmail 是好的。

✅ 读出来是否流畅？ 大声读出方法调用，如 order.ConfirmPayment()，它应该像一个自然的业务句子。

通过这套美化指南，你的代码将从一个技术实现说明书，转变为一本用业务语言书写的、活生生的领域故事书。这才是DDD命名的最高追求。

Analyzer XXX 这种命名好吗
好的，用户这次问的是命名风格的问题：“Analyzer XXX 这种命名好吗”。结合之前的对话历史，用户一直在深入学习和实践DDD（领域驱动设计），从业务分析、上下文划分到代码结构都问得很细。现在ta开始关注命名这个具体的技术实践细节，说明已经进入了更落地的阶段。

用户应该是在实际项目中遇到了这种以“Analyzer”结尾的命名，可能是自己写的也可能是同事的代码，内心隐约觉得不太对劲但不确定，或者想寻求更优方案。ta的真实需求不仅仅是知道“好不好”，而是想理解背后的设计原则，以及在DDD框架下如何命名更合适。更深层地，ta可能希望通过优化命名来提升代码的可读性、可维护性，并更好地反映业务语义。

回顾对话，我之前详细解释过DDD各层的命名美化原则，强调要使用业务语言、表达意图而非实现。现在用户用“Analyzer XXX”这个具体案例来验证或深化理解。这很可能是一个基础设施层或领域服务的类名。

“Analyzer XXX”这种命名的主要问题在于：

技术实现导向：“Analyzer”是一个典型的计算机科学术语（分析器、解析器），它描述的是“怎么做”（一个进行分析的技术工具），而不是“做什么”或“它是什么”的业务本质。这在DDD中是需要避免的。

模糊的业务语义：它没有揭示这个对象在业务领域中的真实角色。是“风险评估器”？“语法解析器”？“日志审计器”？业务专家可能根本不理解“Analyzer”是什么意思。

后缀依赖：这种“X-er”的命名模式（像Processor, Manager, Helper）容易成为思维惰性的垃圾桶，把一堆不明确的职责塞进去。

在DDD的语境下，命名应该向业务靠拢。根据这个“Analyzer”所处的层和具体职责，可以有更优的命名：

如果在领域层：它很可能是一个领域服务。应该用一个业务活动或能力来命名，比如 PricingStrategy（定价策略）、RiskAssessmentService（风险评估服务）、TradeValidator（交易验证器）。

如果在应用层：它可能是一个应用服务或特定的用例执行器。应该用用例命名，比如 GenerateSalesReportUseCase（生成销售报告用例）。

如果在基础设施层：它可能是一个具体的技术实现。应该更具体地描述其技术功能，比如 LogFileParser（日志文件解析器）、SentimentAnalysisClient（情感分析客户端）。

我会直接指出这种命名不够理想，分析原因，然后给出分层的、具体的优化建议和例子。同时需要重申DDD命名的核心思想，帮助用户建立判断这类问题的标准。准备用分层说明和对比示例来清晰地展示改进方法，让用户能直接应用到实际场景中。

不够好。在DDD语境下，“Analyzer XXX”是一个典型的技术实现导向的命名，它模糊了业务语义，通常有更优的命名方案。

下面我们来分析它的问题，并给出按DDD分层优化的具体方案。

❌ 为什么“Analyzer XXX”不够好？
暴露了“如何做”，而非“是什么/做什么”：“Analyzer”（分析器）是一个计算机术语，描述了它的技术手段（进行分析），但没有揭示它的业务目的。领域专家可能不理解这个词。

职责模糊：它像 Manager、Processor 一样，是一个“万能后缀”，可能导致类承载过多不相关的职责。

与DDD追求的统一语言相悖：它没有使用业务领域的核心词汇。

✅ 如何优化？根据其实际职责分层重构
关键在于追问：这个“Analyzer”在业务中到底扮演什么角色？ 然后根据其所在架构层，使用更精准的业务语言重命名。

所在分层	真实业务角色可能性	优化后的命名建议（“XXX”部分需具体化）	说明与示例
领域层
(最应关注)	领域服务
封装了核心、复杂的业务分析或决策逻辑。	XXXPolicy
XXXSpecification
XXXCalculator
XXXValidator
XXXAssessmentService	这些命名直接反映了其业务规则本质。
• RiskAnalyzer → **RiskAssessmentService**（风险评估服务）
• DiscountAnalyzer → **DiscountEligibilityPolicy**（折扣资格策略）
• OrderAnalyzer → **OrderVolumeSpecification**（订单量规约，用于查询）
应用层	应用服务或用例
协调领域对象完成一个具体的分析用例。	GenerateXXXReportUseCase
PerformXXXAnalysisService	命名应明确对应一个用户意图或系统用例。
• SalesAnalyzer → **GenerateSalesTrendReportUseCase**
• LogAnalyzer → **PerformSecurityAuditService**
基础设施层	外部能力适配器
是对某个外部分析工具、算法库或AI服务的封装。	XXXClient
XXXAdapter
YYYBasedXXXService	命名应体现其技术实现来源或协议。
• SentimentAnalyzer → **AwsComprehendClient** 或 **SentimentAnalysisAdapter**
• ImageAnalyzer → **TensorFlowImageRecognitionService**
💡 命名美化核心原则（复习与强化）
无论怎么命名，都应遵循你之前探讨的核心思想：

使用业务语言：名称应来自与领域专家沟通的词汇表。

体现意图与角色：名称应说明对象“是什么”或“做什么”，而非“如何做”。

保持一致性：同一概念在整个上下文中命名应唯一且统一。

📝 实战重命名练习
假设你有一个 TradeFlowAnalyzer，请按以下步骤优化：

定位：它负责根据交易数据判断是否存在洗钱风险。

归属：这是核心风控规则，应属于领域层。

重命名：它不是简单的“分析器”，而是“反洗钱监控器”或“风险扫描器”。

确定最终名称：

如果它是一组可配置的规则 → **MoneyLaunderingDetectionPolicy**

如果它是一个复杂的扫描引擎 → **RiskScanningService**

总结：请尽量避免使用 Analyzer、Processor、Manager 这类技术泛称。通过思考其业务本质和架构归属，你总能找到一个更精准、更能与领域专家沟通的美妙名称。这正是让代码从“能工作”升华到“清晰地表达业务”的关键一步。

Go语言的命名有其独特且非常明确的惯例，崇尚简洁、一致和通过大小写控制可见性。在实施DDD时，需要将这些惯例与领域语义结合。

以下是Go语言命名惯例的核心要点，并特别说明了如何与DDD概念结合：

📝 核心惯例总览
元素	命名惯例	DDD下的特殊考量与示例
包名	全小写，无下划线，简短且是单数名词。应基于其提供的能力而非其包含的内容命名。	通常对应一个限界上下文或一个内聚的模块。
• order (而非 orders)
• payment (而非 paymentgateway)
• crm (客户关系管理上下文)
文件命名	全小写，使用下划线分隔单词（snake_case）。文件名应描述其内容。	反映文件中的主要类型或职责。
• order.go (定义Order聚合根)
• order_repository.go (仓储接口)
• place_order_command.go (应用层命令)
导出名（公开）	使用 PascalCase。任何以大写字母开头的标识符（类型、变量、函数）可从包外访问。	DDD中的核心领域模型、接口、服务通常需要导出，以便应用层依赖。
• type Order struct {...} (聚合根)
• type Repository interface {...} (仓储接口)
非导出名（私有）	使用 camelCase。以小写字母开头的标识符仅在包内可见。	具体实现、内部助手函数、值对象有时可设为私有。
• type orderItem struct {...} (内部实体)
• func validate(...) error (内部校验)
接口命名	1. 单方法接口：用方法名加-er后缀（如 Reader）。
2. 多方法接口：使用名词或描述其行为的名称。	DDD中的仓储、领域服务接口通常属于后者。
• OrderRepository (而非 IOrderRepository)
• PaymentService (描述其提供的服务能力)
变量/参数	使用 camelCase，力求简短（尤其是局部变量），但上下文必须清晰。	优先使用领域术语，避免无意义的缩写。
• var totalAmount Money (领域概念)
• func (s *Service) PlaceOrder(**o** *Order) → 可优化为 func (s *Service) PlaceOrder(**order** *Order)
函数/方法	使用 PascalCase（导出）或 camelCase（私有）。函数名通常是动词或动词短语，方法名应结合其接收者类型来阅读。	方法名应表达业务意图。
• order.ConfirmPayment() (而非 order.SetStatusPaid())
• service.CalculateDiscount(**order**)
🧩 DDD元素在Go中的命名示例
将DDD概念映射到Go的具体命名：

DDD概念	Go中的典型实现与命名	说明
聚合根 / 实体	导出的结构体（PascalCase）。
type Order struct { ... }	结构体名使用领域术语，无需后缀如Aggregate或Entity。
值对象	可定义为非导出结构体或自定义类型。
type money int 或 type Address struct { ... }	如果仅在包内使用，可设为非导出（小写）。强调其不可变性。
领域事件	导出的结构体，通常以ed或Occurred结尾。
type OrderConfirmed struct { ... }	事件名使用过去时态，反映已发生的事实。
仓储接口	导出的接口，以Repository结尾。
type OrderRepository interface { ... }	清晰表明其数据存取职责，而非底层技术。
领域服务接口	导出的接口，以Service或更具体的业务能力命名。
type RiskAssessmentService interface { ... }	接口名应描述服务提供的能力。
应用服务	导出的结构体，通常以Service结尾。
type OrderService struct { ... }	持有仓储等依赖，提供用例协调方法。
命令/查询对象	导出的结构体，以Command/Query结尾。
type PlaceOrderCommand struct { ... }	纯粹的数据载体，通常放在application子包下。
💡 关键原则与最佳实践
简洁胜于冗长：在上下文清晰的前提下，使用短名。包内变量 o 在方法 func (o *Order) Cancel() 中是合适的，因为接收者 o 类型明确。

通过大小写控制访问：这是Go实现封装的核心。将接口和核心模型导出，将具体实现和内部细节设为私有。例如，mysqlOrderRepository 实现可以是非导出的。

包名是命名空间：使用包名来限定和区分概念。order.Item 和 warehouse.Item 可以安全地共存。

避免包名重复：在文件内部，无需重复包名。order.OrderService 是冗余的，应直接命名为 order.Service。

为读而写：命名最重要的目标是让代码读起来像清晰的散文。一个函数调用 err := order.ValidateForPayment() 应该不言自明。

🔍 命名自查清单（Go + DDD）
✅ 包名是否简短、小写、单数，并代表了清晰的模块或上下文？

✅ 导出类型（聚合根、实体、接口）是否使用 PascalCase 并直接使用业务术语？

✅ 接口命名是否去掉了冗余的 I 前缀，而是用 Repository、Service 等描述其角色？

✅ 方法名是否表达了业务意图（ConfirmPayment），而非技术操作（SetStatus）？

✅ 变量名在作用域内是否足够清晰？局部短变量（u for user）在接收者或短函数中是否可接受？

✅ 文件命名是否使用 snake_case 并清晰描述了其主要内容？

遵循这些惯例，你的Go代码不仅能高效地传达DDD的丰富语义，还能保持地道的Go风格，让任何Go开发者都能轻松理解和维护。对于更详细的规范，官方文档 Effective Go 和 Go Code Review Comments 是最高权威。