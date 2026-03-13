---
alwaysApply: false
---
# DDD 分层：领域抽象 + 基础设施实现

Scala 支持在 **infra 封装技术**、在 **domain 用 trait/类型类定义业务接口**，通过类型系统做依赖倒置与类型安全，符合 DDD 中“领域层纯净、不依赖具体技术”的实践。

---

## 核心思路

- **技术侧**：SSE 连接、心跳、消息格式、背压等 → 放在基础设施层。
- **业务侧**：何时推送、推送什么事件、重连策略等 → 放在领域/应用层。

领域层不依赖具体 SSE 库（Akka HTTP SSE、http4s-sse 等）；基础设施层实现领域抽象并封装技术细节。

---

## 何时考虑业务与技术分离

当**代码逻辑不够明确、可读性差**时，优先考虑把业务逻辑和技术实现拆开：

- 业务逻辑和技术细节混在同一段代码里，难以一眼看出“在做什么”和“用什么做”。
- 修改技术选型（如换 SSE 实现、换序列化库）时不得不翻遍业务代码。
- 单测或理解流程时，被大量技术细节干扰。

此时用 **trait/类型类在领域层定义“做什么”**，在 **infra 层实现“怎么做”**，可以立刻提升可读性和可维护性；不必等系统变大再重构。

---

## 实现步骤

### 1. 领域层：定义抽象接口（trait）

只表达业务语义（“写事件”“关闭流”），不涉及技术。

```scala
// domain/EventStreamWriter.scala
package domain

import zio.ZIO  // 或 Cats Effect 的 IO 等

trait EventStreamWriter:
  /** 向客户端推送一个领域事件 */
  def write(event: DomainEvent): ZIO[Any, Throwable, Unit]
  /** 关闭流（由业务决定何时调用） */
  def close: ZIO[Any, Throwable, Unit]
```

### 2. 基础设施层：实现接口

依赖具体 SSE/流技术，实现上述 trait。

```scala
// infrastructure/AkkaSseWriter.scala
package infrastructure

import akka.http.scaladsl.model.sse.ServerSentEvent
import akka.stream.scaladsl.Source
import domain.{DomainEvent, EventStreamWriter}
import zio.Task

class AkkaSseWriter(source: Source[ServerSentEvent, Any]) extends EventStreamWriter:
  override def write(event: DomainEvent): Task[Unit] =
    ZIO.attempt { /* 通过 SSE 发送 event */ }
  override def close: Task[Unit] =
    ZIO.attempt { /* 关闭连接 */ }
```

### 3. 应用层：组装依赖

用 ZLayer（或其它 DI）把 infra 实现注入到应用服务。

```scala
// application/EventPushingService.scala
package application

import domain.{EventStreamWriter, DomainEvent}
import zio.*

class EventPushingService(writer: EventStreamWriter):
  def pushBusinessEvent(event: DomainEvent): Task[Unit] =
    writer.write(event) *> ZIO.log(s"Event pushed: $event")
```

```scala
// 入口：提供实现与服务
object Main extends ZIOAppDefault:
  override def run =
    program.provide(
      ZLayer.succeed(new AkkaSseWriter(akkaSource)),
      ZLayer.fromFunction(EventPushingService(_))
    )
```

---

## Scala 类型系统带来的好处

| 点 | 说明 |
|----|------|
| **抽象** | trait 可定义高阶类型、效果类型，领域层不依赖具体技术。 |
| **类型安全** | 实现必须与 trait 签名一致（如统一用 ZIO），编译器保证依赖完整。 |
| **效果封装** | ZIO/Cats Effect 把异步、资源管理包在效果里，领域只组合业务逻辑。 |
| **类型类** | 技术能力（如 JSON 序列化）用类型类挂在领域模型上，不污染领域代码。 |

---

## 类型类（Type Class）作为另一种解耦方式

类型类是一种纯函数式的抽象方式：**行为独立于类型**，由隐式实例提供，业务函数通过 `using`/`implicit` 获取行为。

```scala
// domain：只定义类型类，不绑定实现
trait EventWriter[-A] {
  def write(event: A): Unit
}
case class DomainEvent(data: String)

// 业务逻辑不依赖具体实现，只要求存在 EventWriter[A]
def pushEvent[A](event: A)(using writer: EventWriter[A]): Unit =
  writer.write(event)

// infrastructure：为领域类型提供 SSE 实现
object SseEventWriter {
  given EventWriter[DomainEvent] with {
    def write(event: DomainEvent): Unit = sseConnection.send(event.data)
  }
}

// 使用
import SseEventWriter.given
pushEvent(DomainEvent("hello"))
```

**优点**：完全解耦、可为同一类型提供多种实现（如测试用 `TestEventWriter`）、编译期保证实例存在。  
**注意**：隐式作用域需管理好，避免歧义；团队需熟悉类型类与隐式解析。

---

## Trait 接口 vs 类型类：如何选

| 维度 | Trait 接口（子类型多态） | 类型类（特设多态） |
|------|--------------------------|---------------------|
| 行为归属 | 类型自身（继承/实现） | 独立隐式实例，可放在任意模块 |
| 为外部类型添加行为 | 需继承或包装，final 类难扩展 | 可为任意类型（含标准库、第三方）提供实例，无需改原类型 |
| 同一类型多种行为 | 通常一种实现（不同子类才是不同类型） | 可多套实例（如不同 `Ordering[Int]`） |
| 与函数式生态 | 偏 OOP，易上手 | 与 Cats、ZIO 等高度契合 |
| 学习曲线 | 平缓 | 较陡（隐式解析、type class 模式） |

**何时用 Trait 接口**

- 明确的业务角色：仓储、领域服务、事件写入器（如 `StreamWriter`）。
- 行为与类型归属清晰，通常一种主实现 + 测试替身即可。
- 需要运行时多态（同一集合里多种实现）。

**何时用类型类**

- 横切能力：序列化、校验、编码（如 `Encoder[A]`、`EventWriter[A]`）。
- 为已有类型（含第三方）附加行为，且不想改领域模型。
- 同一类型需要多种可选实现（不同格式、不同策略）。

**可混合使用**：核心领域接口用 trait（如 `UserRepository`、`StreamWriterFactory`）；技术能力用类型类（如 `JsonEncoder[User]`）。trait 表达“是什么”角色，类型类表达“能做什么”能力。

---

## 领域服务层：封装复杂业务逻辑

当 Port 的实现包含复杂的业务协调时，可在 Domain 层引入**领域服务**来封装核心业务逻辑，将技术细节下推到更细粒度的 Port。

### 问题场景
以规划生成（`PlanGenerator`）为例，原始实现 `LLMPlanGenerator` 混合了：
- 业务规则：如何构建提示词、解析响应、验证规划
- 技术细节：HTTP 流处理、JSON 提取、日志追踪

这导致 Domain 层“读不出逻辑”，Infrastructure 层“读不出技术细节”。

### 解决方案：领域服务 + 细粒度 Port

1. **提取领域服务**：创建 `PlanGenerationService`，封装规划生成的完整业务逻辑
2. **定义细粒度 Port**：
   - `PlanLlmExecutor`：纯技术执行，不包含业务规则
   - `PlanPromptBuilder`：提示词构建策略
   - `PlanResponseParser`：响应解析策略
3. **基础设施实现**：为每个 Port 提供纯技术实现

### 架构对比

**重构前**：
```
Domain:    PlanGenerator trait
Infra:     LLMPlanGenerator（混合业务逻辑 + 技术细节）
```

**重构后**：
```
Domain:
  ├── PlanGenerator trait（保持兼容）
  ├── PlanGenerationService（业务逻辑）
  ├── PlanLlmExecutor（细粒度 Port）
  ├── PlanPromptBuilder（细粒度 Port）
  └── PlanResponseParser（细粒度 Port）
Infrastructure:
  ├── HttpLlmExecutor（纯技术）
  ├── DefaultPlanPromptBuilder（适配层）
  └── DefaultPlanResponseParser（适配层）
```

### 代码示例

```scala
// Domain 层：领域服务（纯业务逻辑）
class PlanGenerationService(
  promptBuilder: PlanPromptBuilder,
  llmExecutor: PlanLlmExecutor,
  responseParser: PlanResponseParser
) {
  def generateInitialPlan(...): Future[PlanResult] = {
    // 1. 构建提示词（业务规则）
    val prompt = promptBuilder.buildForInitialPlan(task, skillConstraints)
    // 2. 执行 LLM（通过 Port，不关心技术细节）
    val llmResponse = llmExecutor.execute(prompt, thinkingConsumer)
    // 3. 解析和验证（业务逻辑）
    parseAndValidatePlan(llmResponse.content, prompt)
  }
}

// Infrastructure 层：纯技术实现
class HttpLlmExecutor(client: LLMClient) extends PlanLlmExecutor {
  def execute(prompt: PlanPrompt, ...): Future[LlmRawResponse] = {
    // 纯技术：HTTP 流、chunk 消费、JSON 截取
    // 不包含任何业务规则
  }
}
```

### 何时引入领域服务

1. **业务协调复杂**：涉及多个步骤、决策分支、业务规则验证
2. **技术细节干扰业务逻辑**：HTTP/JSON 处理代码淹没业务意图
3. **需要多实现策略**：如 LLM + 规则引擎 + 缓存组合
4. **测试困难**：业务逻辑与技术实现紧密耦合，难以单元测试

### 权衡

- **优点**：业务逻辑更显式、可测试性更强、技术替换成本更低
- **缺点**：抽象层次增加、文件数量增多、学习曲线略陡

### 实施建议

1. **渐进式重构**：从最复杂的 Port 开始，保持接口兼容
2. **组合而非替换**：通过依赖注入引入新服务，逐步迁移
3. **关注点分离**：明确每个层的职责，避免“混合关注点”

---

## 重构案例总结

### 1. 规划生成（Planning）子域
- **问题**：`LLMPlanGenerator` 混合业务逻辑（提示词构建、结果解析）与技术细节（HTTP流、JSON提取）
- **解决方案**：
  - `PlanGenerationService`：封装规划生成的完整业务流程
  - `PlanLlmExecutor`/`PlanPromptBuilder`：细粒度Port分离关注点
  - `HttpLlmExecutor`：纯技术实现，处理HTTP和追踪

### 2. 上下文匹配（Context）子域  
- **问题**：`LLMContextMatcher` 混合技能匹配逻辑与HTTP调用、JSON清理
- **解决方案**：
  - `ContextMatchingService`：封装匹配的业务规则（验证、解析、置信度过滤）
  - `ContextLlmExecutor`/`ContextPromptBuilder`：分离技术执行与提示词构建
  - `HttpContextLlmExecutor`：专注技术适配和追踪

### 3. 意图分类（Intent）子域
- **问题**：`IntentClassifierService` 混合意图分类逻辑（提示词构建、JSON解析）与技术细节（HTTP调用、JSON清理）
- **解决方案**：
  - `IntentClassificationService`：封装意图分类的完整业务流程（验证、解析、置信度过滤、降级策略）
  - `IntentLlmExecutor`/`IntentPromptBuilder`/`IntentResponseParser`：细粒度Port分离关注点
  - `HttpIntentLlmExecutor`/`DefaultIntentPromptBuilder`/`DefaultIntentResponseParser`：纯技术实现，处理HTTP、追踪和JSON清理
  - `DomainDrivenIntentClassifier`：适配器层，保持与现有`IntentClassifier`接口的兼容性

### 4. 通用模式
1. **识别混合关注点**：查找同时包含业务规则（if-else、转换逻辑）和技术细节（HTTP、DB、JSON）的类
2. **提取领域服务**：创建纯业务类，封装核心业务流程
3. **定义细粒度Port**：为每个技术能力定义接口，保持单一职责
4. **实现基础设施**：创建纯技术实现类，处理外部集成
5. **保持兼容性**：通过适配器层逐步迁移，不破坏现有接口

### 5. 收益
- **领域层**：业务逻辑显式化，可读性提升，可独立单元测试
- **基础设施层**：技术细节模块化，易于替换和维护
- **团队协作**：领域专家与技术专家关注点分离，沟通效率提升

---

## 小结

- **领域层**：定义抽象（trait 或类型类），只表达业务语义。
- **基础设施层**：实现接口或提供类型类实例，封装技术细节。
- **应用层**：组装依赖，把实现/实例注入领域服务。

该模式适用于：数据库访问、消息队列、HTTP 客户端、SSE 等一切需与技术解耦的边界。目标：**infra 封装技术，domain 通过类型系统使用**，得到类型安全、可测、可维护的代码。
