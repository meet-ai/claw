---
alwaysApply: false
---
# 组合根（Composition Root）

## 是什么

**组合根**是应用里**唯一**负责「创建并组装所有依赖」的入口。  
业务代码（Application、Domain、Infrastructure）只通过构造函数接收依赖，不在内部 `new` 其他服务；谁创建这些对象、把谁注入给谁，全部在组合根里完成。

## 放在哪一层

- 属于 **API/入口层**（如 `api/Routes`、`Main`），**不是** Application 层。
- Application 层里的编排类、ApplicationService 是**被组装的对象**；组合根负责实例化它们并注入依赖。

## App 层能不能「通过依赖注入」拿到依赖？

- **能**。Application 层**就是**通过依赖注入（通常是构造器注入）**接收**依赖的：组合根（或 DI 容器）把 LLMClient、PlanGenerator、GraphRunner 等实例传给 App 的构造函数，App 只声明「我需要这些接口」，不自己 `new` 实现类。所以：**App 层被注入依赖 ✅**；**组合根负责注入给 App ✅**。
- **不能**的是：App 层**自己 new 实现类并决定把谁注入给谁**（即 App 不做「组装」）。总结：**接收注入**可以且应当；**动手组装**只在组合根。

## App 层算不算「组装依赖」？

- **不算**。只有**创建（new）并把人/实例传给谁**才叫组装；这件事只在组合根做。
- App 层在用例里**调用**已注入的依赖（如 `planGenerator.generatePlan(...)`），或把数据/领域对象当参数传给 Domain。
- Domain 定义 Port（接口），实现类在 Infra 或 App；组合根创建这些实现并**注入给 App**，App 在流程里**调用**这些接口。

## 做什么

1. **创建**：Config、Infrastructure 实现（支付网关、Repository 等）、Domain 接口的 Infra 实现、Application 层编排类/Service。
2. **组装**：按依赖关系依次 `new`，把下层实例传入上层构造函数（如 `new ProcessOrder(riskClient, paymentClient, ...)`，再 `new OrderAppService(processOrder, ...)`）。
3. **交给入口**：把组装好的应用服务交给 HTTP handler / CLI 等，请求进来时只调用已组装好的对象，不再创建。

## 示例（以交易系统为例）

- 组合根：API 层（如 `api/Routes`）里装配并暴露 `orderAppService`。
- 在其中：`new RiskClient(...)`、`new PaymentClient(...)`、`new ProcessOrder(riskClient, paymentClient, ...)`、`new OrderAppService(processOrder, ...)` 等，最后把 `OrderAppService` 交给 HTTP handler 使用。
- 业务代码（如 `ProcessOrder`、`OrderAppService`）内部不 `new` 依赖，只通过构造参数接收。

## 与依赖注入（DI）的关系

- **依赖注入**：类不自己 `new` 依赖，而是由**外部**通过构造函数（或 setter）把依赖**传进来**，这叫「注入」。
- **组合根**：就是「做依赖注入的那个外部」——唯一一处决定「new 哪个实现类、把谁传给谁」的代码。所以：**组合根 = 依赖注入发生的地方**；用构造函数传参的方式叫「构造器注入」，组合根里那一串 `new A(); new B(a); new C(b)` 就是在做构造器注入。
- 不用 DI 容器（如 Guice）时，组合根就是手写的那一段装配代码；用容器时，容器的配置/模块相当于「声明式的组合根」，但「只在最外层装配」这一点不变。

## 用 DI 容器了，是不是就不需要组合根了？

- **仍然需要**。用 DI 容器只是把「谁 new 谁、谁传给谁」从手写代码变成**配置/注册**（如 `bind[Greeter].to[ConsoleGreeter]`）和**在入口处 resolve 根对象**（如 `container.get[OrderAppService]`）。那一段「配置 + 在 Main/Routes 里 resolve 并交给 HTTP handler」的代码，就是组合根；**唯一在最外层做装配**的原则不变，只是装配方式从显式 `new` 变成了容器 resolve。
- 若没有组合根：要么业务代码里到处 `new` 实现类（依赖具体类、难测、难换），要么容器在多层被随意 resolve（装配逻辑分散）。所以：**依赖注入 ≠ 取消组合根**；组合根是「谁来做注入」的那一个入口，用不用容器都要有。

## 用 @Inject 注解不是就不用 new 了吗？

- **对，业务类里不用写 new**；`@Inject` 表示「我需要这个依赖」，容器在构造时帮你传入。但**谁规定「PaymentClient 用 PaymentGatewayClient、不用 StubPaymentClient」？** 这个决策必须在某处写下来——那就是**绑定/配置**（如模块里 `bind(PaymentClient).to(PaymentGatewayClient)` 或注解 `@ImplementedBy(ConsoleGreeter)`）。这一块「规定接口对应哪个实现」的配置，就是组合根的一部分；容器只是按你的配置去 `new` 并注入。
- 总结：**谁 new** 可以交给容器，**谁决定「用哪个实现」** 仍要集中在一处（配置/模块 + 入口 resolve），那一处就是组合根。`@Inject` 只解决「声明需要」，不解决「选哪个实现」；选实现仍在组合根。

## 简单代码示例（以交易为例）

```scala
// ---------- Domain：只定义接口（Port） ----------
package domain
trait PaymentClient { def charge(orderId: String, amount: Money): Future[PaymentResult] }

// ---------- Infrastructure：实现接口 ----------
package infrastructure
class PaymentGatewayClient extends domain.PaymentClient {
  override def charge(orderId: String, amount: Money): Future[PaymentResult] = { ... }
}

// ---------- Application：只接收接口，不 new 实现 ----------
package application
class ProcessOrder(paymentClient: domain.PaymentClient) {
  def run(cmd: PlaceOrderCommand): Future[OrderResult] = { ... }
}

// ---------- API：组合根 = 唯一 new + 注入的地方 ----------
package api
object Routes {
  private def orderAppService: OrderAppService = {
    val paymentClient: domain.PaymentClient = new infrastructure.PaymentGatewayClient
    val processOrder = new application.ProcessOrder(paymentClient)
    new application.OrderAppService(processOrder)
  }
  def placeOrder(req: Request): Future[Response] = orderAppService.placeOrder(toCommand(req))
}
```

- **依赖注入**：`ProcessOrder(paymentClient)` 的 `paymentClient` 是「注入」进来的，App 没写 `new PaymentGatewayClient`。
- **组合根**：`Routes.orderAppService` 里决定用 `PaymentGatewayClient`，并把它传给 `ProcessOrder`；若以后要换成别的实现，只改这一处。

## 原则

- **唯一**：整应用只有一个组合根（或按入口拆成少数几个，如 Routes + 测试用的 TestMain）。
- **靠边**：放在程序最外层（API/Main），不放进 Domain 或 Application 包内。
- **只做装配**：不写业务逻辑，只做「谁 new 谁、谁传给谁」。
