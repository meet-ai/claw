---
alwaysApply: false
---
## 在 Infra 层实现的条件（同时满足）：
* 实现 Domain 层定义的接口
* 只包含技术细节，没有业务规则
* 如果换技术方案，需要重写这部分代码

##  是否放 infra 判断标准
📊 决策矩阵
问题	回答 Yes	回答 No	分数
1. 依赖方向正确吗？	infra ← domain (端口)	infra → domain (实现)	20分
2. 职责单一吗？	只做技术适配	包含业务逻辑	20分
3. 可测试吗？	可 Mock/Stub	强耦合难测试	20分
4. 错误处理完整吗？	转换外部异常	直接抛出原始异常	20分
5. 配置外部化吗？	依赖注入配置	硬编码配置	20分
总分 ≥ 80分：代码正确 ✅

## Infra 职责边界（技术集成层）
- **Infra = 第三方技术 API + 技术集成层（Repository/Gateway/Adapter）**
- **只负责技术实现 + 无业务规则的映射逻辑**

### 什么是技术集成层
技术集成层即**端口-适配器（Port-Adapter）里的适配器层**，负责把外部技术“接到”领域抽象上，本身不包含业务规则。

- **职责**：实现 Domain 定义的端口接口；调用具体技术（DB/HTTP/SDK/MQ/FS）；做领域对象与技术 DTO/Model 之间的简单映射。
- **典型形态**：Repository 实现（MySQLUserRepository）、Gateway 实现（StripePaymentGateway）、外部 API 的 Client 封装（OpenAIChatClient）、消息发布实现（KafkaEventPublisher）等。
- **依赖关系**：Domain 定义“需要什么能力”（接口），技术集成层“用哪种技术实现”（实现类），依赖方向永远是 **Infra → 实现 Domain 的 Port**，Domain 不依赖任何具体技术。
- **“集成”的核心含义**：在**同一个 Domain 端口接口**下，可以挂接多种不同的技术实现（例如 MySQL/Postgres、OpenAI/Anthropic、本地实现等），由装配/配置决定实际接入哪一种或哪几种。
- **为何单独强调**：没有这一层时，业务会直接依赖具体库（如 `*sql.DB`、`stripe.Client`），难以测试、难以换技术；有这一层后，可 Mock、可替换实现，Domain 只依赖稳定接口。

### 什么是第三方 API 的 Domain 层通用接口
指**在 Domain 层（或 shared）定义的、用来抽象“某类外部能力”的接口**，不暴露具体厂商或协议，只表达业务需要的操作语义。Infra 里再为每个具体第三方提供实现。

- **定义位置**：Domain 包（如 `domain/order`）或共享端口包（如 `domain/port`），**不能**放在 infra 包。
- **命名与语义**：用**领域语言**命名，不出现技术名。例如：`OrderRepository`（不是 MySQLOrderRepo）、`PaymentGateway`（不是 StripeClient）、`LLMClient` 或 `ChatCompletionProvider`（不是 OpenAIClient）。方法参数与返回值用领域类型（Entity、VO、领域 DTO），不用 HTTP 请求/响应或 SDK 类型。
- **典型写法（Go）**：
```go
// Domain 层定义：业务需要“按 ID 取订单”“保存订单”
type OrderRepository interface {
    GetByID(ctx context.Context, id OrderID) (*Order, error)
    Save(ctx context.Context, order *Order) error
}

// 业务需要“调用大模型补全”，不关心是 OpenAI 还是本地模型
type ChatCompletionProvider interface {
    Complete(ctx context.Context, req ChatCompletionRequest) (*ChatCompletion, error)
}
```
- **多实现**：同一接口在 Infra 可有多种实现（生产实现 + 测试用 Mock、或 MySQL/Postgres 两种 Repository）。由装配层（main/wire）根据配置注入具体实现。
- **与“第三方 API”的关系**：第三方 API = 具体技术（如 OpenAI HTTP API、Stripe SDK）。Domain 层通用接口 = 对这些能力的业务抽象。技术集成层 = 实现该接口并内部调用第三方 API，做好参数/结果的映射与异常转换。

### 允许出现在 Infra 的逻辑
- 调用数据库、缓存、MQ、HTTP、SDK、文件系统等第三方技术
- 领域对象 ↔ 技术 DTO/ORM Model 之间的**简单映射**：
  - 字段一一拷贝
  - 简单类型/格式转换（时间、金额、ID 包装/拆解等）
- 为完成上述映射而**调用领域对象/领域服务的方法**，获取已经按业务规则计算好的值（例如 `order.ShippingFee()`）

### 禁止出现在 Infra 的逻辑
- 任意体现业务含义的 if/else / switch（如“满 100 包邮”“大客户免运费”“状态从 A 才能到 B”）
- 任何改变领域状态流转、权限、额度、风控规则的判断与计算

### 判定规则：映射 vs 业务
- 若 **技术栈不变，只是业务规则改变，这段代码需要改** → 这是业务逻辑，必须在 Domain
- 若 **仅是字段投影/格式转换，业务规则变化时通常不需改** → 这是映射逻辑，可以放在 Infra
- 若映射需要复杂业务规则：
  - 业务规则封装在领域对象/领域服务中（Domain）
  - Infra 只调用领域方法拿结果，再做数据投影

## Refactor 规则：Infra 中的非纯技术实现

若发现 **infra 里的实现不全是“第三方 API 调用”或“技术实现”**（例如还包含 prompt 设计、解析规则、业务编排等），应：

1. **把第三方/技术依赖抽象成接口（Port）**，在 Domain（或 shared）定义
2. **把“依赖该第三方的逻辑”迁到 Domain**，Domain 内实现并只依赖该接口
3. **Infra 只保留**：实现该接口的薄适配器（调第三方 API + 必要的数据/异常转换）

一句话：**“依赖第三方的业务/领域逻辑”在 Domain 通过接口调用；“怎么调第三方”的实现在 Infra。**

## 常见目录结构

📊 外部依赖分类总览
1. 持久化存储类
依赖类型	领域层接口示例	基础设施层实现示例	说明
关系型数据库	TaskRepository, UserRepository	MySQLTaskRepository, PostgresUserRepository	CRUD操作，事务管理
文档数据库	DocumentStore, LogRepository	MongoDBDocumentStore, CouchDBLogRepository	半结构化数据存储
键值存储	Cache, SessionStore	RedisCache, MemcachedSessionStore	缓存、会话、临时数据
时序数据库	MetricsRepository, TimeSeriesStore	InfluxDBMetricsRepo, PrometheusClient	监控指标、时间序列数据
向量数据库	VectorStore, EmbeddingRepository	PineconeClient, MilvusClient, WeaviateClient	向量相似性搜索，AI记忆
搜索引擎	SearchIndex, FullTextSearch	ElasticsearchClient, SolrClient	全文检索、复杂查询
对象存储	BlobStorage, FileRepository	S3BlobStorage, MinIOClient, AzureBlobStorage	大文件、二进制对象
2. 外部服务/API类
依赖类型	领域层接口示例	基础设施层实现示例	说明
AI/ML服务	LLMClient, EmbeddingService	OpenAIClient, AnthropicClient, LocalLLMClient	大语言模型调用
知识图谱	KnowledgeGraphClient	Neo4jClient, AWS NeptuneClient	图数据查询与推理
支付网关	PaymentGateway	StripeClient, PayPalClient, AlipayClient	支付处理
短信/邮件服务	NotificationService	TwilioSMSClient, SendGridEmailClient, AWS SES	发送通知
地图/位置服务	GeocodingService, RoutingService	GoogleMapsClient, MapboxClient	地理编码、路径规划
身份认证/授权	AuthProvider, OAuthService	OIDCClient, Auth0Client, KeycloakClient	用户认证、单点登录
文件处理服务	DocumentProcessor, OCRService	AWS TextractClient, GoogleVisionClient	文档解析、OCR
3. 消息与事件类
依赖类型	领域层接口示例	基础设施层实现示例	说明
消息队列	EventPublisher, MessageQueue	KafkaPublisher, RabbitMQClient, AWS SQS	异步消息传递
流处理平台	StreamProcessor	KafkaStreams, FlinkClient, SparkStreaming	实时数据流处理
WebSocket服务	RealTimeClient, WebSocketHub	SocketIOClient, AWS API Gateway WebSocket	实时双向通信
服务网格	ServiceDiscovery, RPCClient	ConsulClient, gRPCClient, IstioAdapter	服务发现、RPC调用
4. 监控与可观测性
依赖类型	领域层接口示例	基础设施层实现示例	说明
指标收集	MetricsCollector	PrometheusExporter, StatsDClient, DatadogClient	应用指标收集
分布式追踪	Tracer, SpanExporter	JaegerClient, ZipkinClient, OpenTelemetry	请求链路追踪
日志聚合	LogExporter, StructuredLogger	ELKClient, LokiClient, SplunkClient	日志收集与分析
异常监控	ErrorTracker	SentryClient, RollbarClient, BugsnagClient	错误报告与监控
5. 基础设施服务类
依赖类型	领域层接口示例	基础设施层实现示例	说明
配置中心	ConfigProvider, FeatureFlagClient	ConsulConfigClient, ZooKeeperClient, LaunchDarklyClient	动态配置管理
密钥管理	SecretManager, CryptoService	HashiCorpVaultClient, AWS KMS Client, Azure Key Vault	密钥、密码安全管理
CDN服务	CDNClient, AssetDelivery	CloudflareCDN, AWS CloudFrontClient	内容分发网络
DNS服务	DNSProvider	Route53Client, CloudDNSClient	域名解析管理
6. 第三方工具/平台
依赖类型	领域层接口示例	基础设施层实现示例	说明
代码仓库	VersionControlClient	GitHubClient, GitLabClient, BitbucketClient	代码托管、CI/CD集成
项目管理	ProjectManagementClient	JiraClient, AsanaClient, TrelloClient	任务管理集成
CRM系统	CRMClient, ContactRepository	SalesforceClient, HubSpotClient	客户关系管理
ERP系统	ERPClient	SAPClient, OracleERPClient	企业资源规划
7. 硬件/物联网相关
依赖类型	领域层接口示例	基础设施层实现示例	说明
IoT平台	DeviceManager, SensorDataClient	AWS IoTClient, Azure IoTHubClient	物联网设备管理
打印机服务	PrinterService, LabelPrinter	CUPSClient, ZebraPrinterClient	物理打印输出
条码/RFID	BarcodeScanner, RFIDReader	ZebraScannerClient, ImpinjRFIDClient	条码/RFID扫描
🏗️ 完整项目结构示例
基于上述分类，您的Agent系统的完整基础设施层结构如下：

go
internal/
└── infrastructure/
    ├── persistence/                  # 持久化层
    │   ├── relational/              # 关系型数据库
    │   │   ├── mysql_task_repository.go
    │   │   ├── postgres_user_repository.go
    │   │   └── sqlite_config_repository.go
    │   ├── document/                # 文档数据库
    │   │   ├── mongodb_log_repository.go
    │   │   └── couchdb_document_store.go
    │   ├── keyvalue/                # 键值存储
    │   │   ├── redis_cache.go
    │   │   └── memcached_session_store.go
    │   ├── vector/                  # 向量数据库
    │   │   ├── pinecone_client.go
    │   │   ├── milvus_client.go
    │   │   └── weaviate_client.go
    │   ├── search/                  # 搜索引擎
    │   │   ├── elasticsearch_client.go
    │   │   └── solr_client.go
    │   └── objectstorage/           # 对象存储
    │       ├── s3_blob_storage.go
    │       └── minio_client.go
    │
    ├── externalapis/                # 外部API集成
    │   ├── ai/                      # AI服务
    │   │   ├── openai_client.go
    │   │   ├── anthropic_client.go
    │   │   ├── huggingface_client.go
    │   │   └── local_llm_client.go
    │   ├── knowledge/               # 知识服务
    │   │   ├── neo4j_client.go
    │   │   └── wikidata_client.go
    │   ├── payment/                 # 支付服务
    │   │   ├── stripe_client.go
    │   │   └── paypal_client.go
    │   ├── notification/            # 通知服务
    │   │   ├── twilio_sms_client.go
    │   │   ├── sendgrid_email_client.go
    │   │   └── slack_webhook_client.go
    │   ├── geospatial/              # 地理空间服务
    │   │   ├── google_maps_client.go
    │   │   └── mapbox_client.go
    │   ├── auth/                    # 认证服务
    │   │   ├── auth0_client.go
    │   │   ├── okta_client.go
    │   │   └── keycloak_client.go
    │   └── processing/              # 处理服务
    │       ├── aws_textract_client.go
    │       └── google_vision_client.go
    │
    ├── messaging/                   # 消息与事件
    │   ├── messagequeue/            # 消息队列
    │   │   ├── kafka_publisher.go
    │   │   ├── rabbitmq_client.go
    │   │   └── aws_sqs_client.go
    │   ├── streaming/               # 流处理
    │   │   ├── kafka_streams_client.go
    │   │   └── spark_streaming_client.go
    │   ├── websocket/               # WebSocket
    │   │   ├── socketio_client.go
    │   │   └── gorilla_websocket_hub.go
    │   └── servicemesh/             # 服务网格
    │       ├── consul_client.go
    │       ├── grpc_client.go
    │       └── istio_adapter.go
    │
    ├── monitoring/                  # 监控与可观测性
    │   ├── metrics/                 # 指标
    │   │   ├── prometheus_exporter.go
    │   │   ├── statsd_client.go
    │   │   └── datadog_client.go
    │   ├── tracing/                 # 追踪
    │   │   ├── jaeger_client.go
    │   │   ├── zipkin_client.go
    │   │   └── opentelemetry_tracer.go
    │   ├── logging/                 # 日志
    │   │   ├── elasticsearch_logger.go
    │   │   ├── loki_client.go
    │   │   └── fluentd_client.go
    │   └── errors/                  # 错误监控
    │       ├── sentry_client.go
    │       └── rollbar_client.go
    │
    ├── infrastructure/              # 基础设施服务
    │   ├── config/                  # 配置
    │   │   ├── consul_config_provider.go
    │   │   ├── etcd_client.go
    │   │   └── launchdarkly_client.go
    │   ├── secrets/                 # 密钥管理
    │   │   ├── hashicorp_vault_client.go
    │   │   ├── aws_kms_client.go
    │   │   └── azure_key_vault.go
    │   ├── cdn/                     # CDN
    │   │   ├── cloudflare_cdn.go
    │   │   └── aws_cloudfront.go
    │   └── dns/                     # DNS
    │       ├── route53_client.go
    │       └── cloud_dns_client.go
    │
    ├── thirdparty/                  # 第三方平台
    │   ├── vcs/                     # 版本控制
    │   │   ├── github_client.go
    │   │   ├── gitlab_client.go
    │   │   └── bitbucket_client.go
    │   ├── projectmgmt/             # 项目管理
    │   │   ├── jira_client.go
    │   │   ├── asana_client.go
    │   │   └── trello_client.go
    │   ├── crm/                     # CRM
    │   │   ├── salesforce_client.go
    │   │   └── hubspot_client.go
    │   └── erp/                     # ERP
    │       ├── sap_client.go
    │       └── oracle_erp_client.go
    │
    └── iot/                         # 物联网/硬件
        ├── iotplatform/             # IoT平台
        │   ├── aws_iot_client.go
        │   └── azure_iot_hub.go
        ├── printing/                # 打印
        │   ├── cups_client.go
        │   └── zebra_printer.go
        └── scanning/                # 扫描
            ├── barcode_scanner.go
            └── rfid_reader.go
💡 关键设计原则
单一接口原则：每个外部依赖在领域层只有一个清晰定义的接口

多实现支持：每个接口可以有多个基础设施层实现

依赖倒置：领域层定义接口，基础设施层实现接口

可测试性：每个外部依赖都可以被Mock或Stub替代

技术透明：领域层完全不知道具体的技术实现

🔄 依赖注入示例
go
// main.go 或 wire.go - 依赖注入配置
func InitializeApp() *application.App {
    // 1. 选择具体的基础设施实现
    taskRepo := persistence.NewMySQLTaskRepository(config.MySQLDSN)
    llmClient := externalapis.NewOpenAIClient(config.OpenAIKey)
    cache := persistence.NewRedisCache(config.RedisURL)
    eventPublisher := messaging.NewKafkaPublisher(config.KafkaBrokers)
    
    // 2. 创建领域服务（注入接口）
    taskService := domain.NewTaskService(taskRepo, llmClient)
    planningService := domain.NewPlanningService(llmClient, cache)
    
    // 3. 创建应用服务
    appService := application.NewAppService(taskService, planningService, eventPublisher)
    
    return application.NewApp(appService)
}
📌 总结
这个分类列表涵盖了现代分布式系统中几乎所有类型的外部依赖。对于您的Agent系统：

必须放在基础设施层：所有需要网络调用、磁盘IO、外部硬件交互的代码

必须定义领域接口：每个外部依赖都应在领域层有对应的业务抽象接口

保持可替换性：每个接口都应有至少两种实现（生产实现 + 测试实现）

这样的架构确保了您的Agent系统核心业务逻辑与技术实现完全解耦，可以轻松更换任何外部依赖而无需修改领域层代码。

本回答由 AI 生成，内容仅供参考，请仔细甄别。

## Infra 职责边界（技术集成层）
- **Infra = 第三方技术 API + 技术集成层（Repository/Gateway/Adapter）**
- **只负责技术实现 + 无业务规则的映射逻辑**

### 允许出现在 Infra 的逻辑
- 调用数据库、缓存、MQ、HTTP、SDK、文件系统等第三方技术
- 领域对象 ↔ 技术 DTO/ORM Model 之间的**简单映射**：
  - 字段一一拷贝
  - 简单类型/格式转换（时间、金额、ID 包装/拆解等）
- 为完成上述映射而**调用领域对象/领域服务的方法**，获取已经按业务规则计算好的值（例如 `order.ShippingFee()`）

### 禁止出现在 Infra 的逻辑
- 任意体现业务含义的 if/else / switch（如“满 100 包邮”“大客户免运费”“状态从 A 才能到 B”）
- 任何改变领域状态流转、权限、额度、风控规则的判断与计算

### 判定规则：映射 vs 业务
- 若 **技术栈不变，只是业务规则改变，这段代码需要改** → 这是业务逻辑，必须在 Domain
- 若 **仅是字段投影/格式转换，业务规则变化时通常不需改** → 这是映射逻辑，可以放在 Infra
- 若映射需要复杂业务规则：
  - 业务规则封装在领域对象/领域服务中（Domain）
  - Infra 只调用领域方法拿结果，再做数据投影
