// MARK: - 并发基础 - async/await
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 并发 (Concurrency) - Swift 5.5+             │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. async/await：结构化并发的核心语法                          │
 │ 2. Task：创建异步任务单元                                    │
 │ 3. Actor：数据隔离，确保线程安全                              │
 │ 4. @MainActor：标记主线程执行                                │
 │ 5. Sendable：安全跨并发域传递的类型                          │
 │                                                             │
 │ ⭐️ 核心概念：                                                │
 │ - async：标记异步函数                                        │
 │ - await：暂停等待异步操作完成                                │
 │ - 结构化并发：任务有明确的生命周期和层级关系                   │
 │                                                             │
 │ ⚠️ 重要注意事项：                                            │
 │ - async 函数只能在 async 上下文或 Task 中调用                │
 │ - await 会暂停当前任务，但不阻塞线程                          │
 │ - Actor 方法调用必须使用 await                               │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// async 函数 - Swift 5.5
// ====================
/*
 💡 核心概念：async 关键字标记异步函数
 - async 函数可以在执行过程中暂停（suspend）
 - 暂停时不阻塞线程，允许其他任务执行
 - 调用 async 函数必须使用 await
 
 ⚠️ 注意：
 - async 函数只能在被允许的上下文中调用
 - 如：另一个 async 函数内、Task 闭包内
 - Task.sleep 使用纳秒为单位
 */
func fetchUserID() async -> Int {
    // 模拟网络请求
    try? await Task.sleep(nanoseconds: 1_000_000_000)  // 1秒
    return 42
}

func fetchUserName(id: Int) async -> String {
    try? await Task.sleep(nanoseconds: 500_000_000)  // 0.5秒
    return "User-\(id)"
}

// ====================
// await 调用 - Swift 5.5
// ====================
/*
 💡 核心概念：await 暂停执行等待异步操作完成
 - await 标记可能的暂停点（suspension point）
 - 暂停时，线程可以执行其他任务
 - 操作完成后恢复执行
 
 ⚠️ 注意：
 - await 不等于"阻塞线程"
 - 它是"暂停当前任务"，释放线程资源
 - 顺序 await 是串行执行
 */
func fetchUserInfo() async {
    print("开始获取用户信息...")

    // 串行执行：先获取 ID，再获取用户名
    let userId = await fetchUserID()
    print("用户ID: \(userId)")

    let userName = await fetchUserName(id: userId)
    print("用户名: \(userName)")
}

// ====================
// 并行执行 (async let) - Swift 5.5
// ====================
/*
 💡 核心概念：async let 并行执行多个异步操作
 - async let 声明后立即开始执行
 - 在 await 时等待结果
 - 多个 async let 可以并行执行
 
 ⚠️ 对比：
 - 顺序 await：一个接一个执行
 - async let：同时开始，最后 await 收集结果
 
 📝 使用场景：
 - 同时请求多个独立的数据源
 - 并行处理多个任务
 */
func fetchAllUsers() async {
    print("并行获取多个用户...")

    // 三个请求同时开始（并行）
    async let user1 = fetchUserID()
    async let user2 = fetchUserID()
    async let user3 = fetchUserID()

    // 等待所有结果（并行等待）
    let users = await [user1, user2, user3]
    print("用户列表: \(users)")
}

// ====================
// Task - Swift 5.5
// ====================
/*
 💡 核心概念：Task 是异步任务的基本单元
 - 从同步上下文创建异步执行环境
 - 支持优先级、取消、继承上下文
 - 结构化并发：子任务的生命周期受父任务控制
 
 ⚠️ Task 类型：
 - Task { }：继承当前上下文（actor、优先级等）
 - Task.detached { }：独立任务，不继承上下文
 - Task { } 在 MainActor 上下文中会继承 MainActor
 
 📝 优先级：
 - .high：用户交互相关
 - .userInitiated：用户发起的任务
 - .medium：默认优先级
 - .low：后台任务
 - .background：最低优先级
 */
func startAsyncTask() {
    // 从同步代码创建异步任务
    Task {
        print("Task 开始")
        await fetchUserInfo()
        print("Task 完成")
    }
}

// Task 优先级
func startHighPriorityTask() {
    Task(priority: .high) {
        print("高优先级任务")
    }
}

// Task 取消
/*
 💡 核心概念：任务取消是协作式的
 - 调用 cancel() 标记任务为已取消
 - 任务内部需要检查取消状态
 - checkCancellation() 会在取消时抛出 CancellationError
 
 ⚠️ 注意：
 - 取消不会立即停止任务
 - 需要在任务中主动检查和处理
 */
func cancellableTask() async {
    let task = Task {
        for i in 1...10 {
            try Task.checkCancellation()  // 检查是否被取消
            print("处理中: \(i)")
            try? await Task.sleep(nanoseconds: 500_000_000)
        }
        return "完成"
    }

    // 2秒后取消
    try? await Task.sleep(nanoseconds: 2_000_000_000)
    task.cancel()

    let result = await task.result
    print("结果: \(result)")
}

// ====================
// @MainActor - Swift 5.5
// ====================
/*
 💡 核心概念：@MainActor 标记主线程执行
 - 主线程是 UI 更新的唯一安全线程
 - @MainActor 确保代码在主线程执行
 - 可以标记函数、属性、类
 
 ⚠️ 使用场景：
 - UI 更新
 - 访问 UI 框架（UIKit/SwiftUI）
 - 与主线程绑定的对象
 
 📝 调用方式：
 - 从非 MainActor 上下文调用需要 await
 - 从 MainActor 上下文调用可以直接调用
 */
@MainActor
func updateUI() {
    print("更新 UI（主线程）")
}

// 整个类标记为 MainActor（常用于 ViewModel）
@MainActor
class ViewModel {
    var data: String = ""

    func refresh() async {
        data = "新数据"
    }
}

// ====================
// Actor - Swift 5.5
// ====================
/*
 💡 核心概念：Actor 提供数据隔离，确保线程安全
 - Actor 内部的状态只能通过 Actor 的方法访问
 - 同一时刻只有一个任务可以访问 Actor 的可变状态
 - 所有对 Actor 的访问都需要 await
 
 ⚠️ 与类的区别：
 ┌─────────────────┬────────────────────┬────────────────────┐
 │     特性        │       Class        │       Actor        │
 ├─────────────────┼────────────────────┼────────────────────┤
 │  引用类型       │        是          │        是          │
 │  线程安全       │      需手动        │       自动         │
 │  状态访问       │      任意线程      │    需要 await      │
 │  继承           │        支持        │      不支持        │
 └─────────────────┴────────────────────┴────────────────────┘
 */
actor Counter {
    private var value = 0

    func increment() -> Int {
        value += 1
        return value
    }

    func getValue() -> Int {
        return value
    }

    func reset() {
        value = 0
    }
}

func useCounter() async {
    let counter = Counter()

    // 所有对 actor 的访问都必须是异步的
    _ = await counter.increment()  // 1
    _ = await counter.increment()  // 2
    let current = await counter.getValue()  // 2

    print("当前值: \(current)")
}

// ====================
// Actor 隔离 - Swift 5.5
// ====================
/*
 💡 核心概念：Actor 隔离保护可变状态
 - Actor 内部的可变状态受保护
 - 外部只能通过 await 调用 Actor 方法
 - nonisolated 标记不参与隔离的方法
 
 ⚠️ 注意：
 - let 属性可以直接访问（不可变，安全）
 - var 属性必须通过方法访问
 - nonisolated 方法不能访问可变状态
 */
actor BankAccount {
    let accountNumber: String  // 不可变，可以直接读取
    private var balance: Double  // 可变，需要通过方法访问

    init(accountNumber: String, initialBalance: Double) {
        self.accountNumber = accountNumber
        self.balance = initialBalance
    }

    func deposit(_ amount: Double) {
        balance += amount
    }

    func withdraw(_ amount: Double) -> Bool {
        if balance >= amount {
            balance -= amount
            return true
        }
        return false
    }

    func getBalance() -> Double {
        return balance
    }

    // nonisolated 函数不参与 actor 隔离
    // 可以同步调用，但不能访问可变状态
    nonisolated func getAccountNumber() -> String {
        return accountNumber
    }
}

// ====================
// Sendable 协议 - Swift 5.5
// ====================
/*
 💡 核心概念：Sendable 类型可以安全地跨并发域传递
 - 值类型（struct, enum）通常是 Sendable
 - 引用类型需要显式声明遵循 Sendable
 - 闭包可以用 @Sendable 标记
 
 ⚠️ 自动遵循 Sendable 的条件：
 - 值类型，且所有成员都是 Sendable
 - 没有存储属性的枚举
 - 最终类，没有存储属性或所有存储属性都是 Sendable
 
 📝 @Sendable 闭包：
 - 不能捕获可变变量
 - 捕获的引用必须是 Sendable 或 actor
 */
struct User: Sendable {
    let id: Int
    let name: String
}

// @Sendable 闭包
func executeInBackground(_ work: @Sendable @escaping () -> Void) {
    Task.detached {
        work()
    }
}

// ====================
// TaskGroup - Swift 5.5
// ====================
/*
 💡 核心概念：TaskGroup 管理并行任务组
 - 动态添加多个子任务
 - 并行执行，收集结果
 - 支持错误处理（withThrowingTaskGroup）
 
 ⚠️ 注意：
 - 子任务会继承父任务的上下文
 - 所有子任务完成后，TaskGroup 才完成
 - 使用 for await 遍历结果（顺序不固定）
 */
func fetchAllData() async -> [Int] {
    await withTaskGroup(of: Int.self) { group in
        // 添加多个并行任务
        for i in 1...5 {
            group.addTask {
                _ = await fetchUserID()  // 模拟异步操作
                return i * 10
            }
        }

        // 收集结果（顺序不固定）
        var results: [Int] = []
        for await result in group {
            results.append(result)
        }
        return results
    }
}

// ====================
// AsyncSequence - Swift 5.5
// ====================
/*
 💡 核心概念：异步序列，元素异步产生
 - 使用 for await 遍历
 - 常见类型：AsyncStream, AsyncThrowingStream
 - 适用于：实时数据流、分页加载
 
 📝 AsyncStream 类型：
 - AsyncStream<T>：产生 T 类型的元素流
 - AsyncThrowingStream<T, Error>：可抛出错误
 */
func processAsyncSequence() async {
    let numbers = AsyncStream(Int.self) { continuation in
        for i in 1...5 {
            continuation.yield(i)  // 产生元素
        }
        continuation.finish()  // 结束流
    }

    // 异步遍历
    for await number in numbers {
        print("数字: \(number)")
    }
}

// ====================
// withCheckedContinuation - Swift 5.5
// ====================
/*
 💡 核心概念：将回调式 API 转换为 async/await
 - continuation.resume() 只能调用一次
 - withCheckedContinuation：调试时检查错误
 - withUnsafeContinuation：生产环境（无检查）
 
 ⚠️ 注意：
 - 必须确保 resume 被调用且只调用一次
 - 忘记调用会导致任务永久挂起
 - 多次调用会导致运行时错误
 */
func fetchWithCallback(completion: @escaping (String) -> Void) {
    // 模拟异步回调
    Task {
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        completion("数据")
    }
}

func fetchDataAsync() async -> String {
    await withCheckedContinuation { continuation in
        fetchWithCallback { result in
            continuation.resume(returning: result)
        }
    }
}

// ====================
// Task Local Values - Swift 5.5
// ====================
/*
 💡 核心概念：任务本地值，在任务层级中传播
 - 使用 @TaskLocal 标记
 - 子任务自动继承父任务的值
 - 适用于：请求追踪、日志上下文
 */
enum TaskLocalKey {
    @TaskLocal static var requestId: String?
}

func logWithContext() {
    // Task local values 使用示例
    // 在实际使用中，值会在异步任务中传播
    print("Task local values 在异步上下文中传播")
}

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ async 标记异步函数，await 等待异步操作                     │
 │ ✅ async let 并行执行多个异步操作                             │
 │ ✅ Task 创建异步任务，支持优先级和取消                         │
 │ ✅ @MainActor 确保代码在主线程执行                            │
 │ ✅ Actor 提供线程安全的数据隔离                               │
 │ ✅ Sendable 协议标记可安全跨并发域传递的类型                   │
 │ ✅ TaskGroup 管理并行任务组                                   │
 │ ✅ AsyncSequence 异步序列，使用 for await 遍历                │
 │ ✅ withCheckedContinuation 将回调转换为 async/await          │
 │                                                             │
 │ 🔍 最佳实践：                                                │
 │   - UI 更新必须使用 @MainActor                               │
 │   - 共享可变状态使用 Actor                                   │
 │   - 并行任务使用 TaskGroup 或 async let                      │
 │   - 注意任务取消的协作式处理                                  │
 └─────────────────────────────────────────────────────────────┘
 */
