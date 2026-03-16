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
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 🔑 给 C++ 开发者：Swift 并发和「线程」的关系（必读）
// ====================
/*
 如果你写过 C++ 的 std::thread、std::async、std::future，容易用「线程」来想 Swift，
 但 Swift 并发的抽象是「任务 + 调度」，不是「你显式创建/管理线程」。

 ┌──────────────────────────────────────────────────────────────────────────┐
 │ 对比理解                                                                   │
 ├──────────────────────────────────────────────────────────────────────────┤
 │ C++ 思维：你创建线程 (std::thread)，线程上跑函数，你要自己管同步、锁。     │
 │ Swift 思维：你创建「任务」(Task) 或写 async 函数，由「Swift 运行时」决定   │
 │            这些任务在哪些线程上跑、何时挂起、何时恢复。你不管线程，管任务。 │
 ├──────────────────────────────────────────────────────────────────────────┤
 │ 粗略类比（仅帮助直觉）：                                                   │
 │ - Swift 的 Task ≈ 一个可被调度的「工作单元」，类似 std::async 返回的 future │
 │ - async/await ≈ 协作式挂起/恢复，不占着线程傻等（不像 future.get() 阻塞）  │
 │ - 线程：运行时内部有一个「线程池」，线程数量通常 ~CPU 核数，由运行时调度   │
 └──────────────────────────────────────────────────────────────────────────┘

 一、谁在「执行」？—— 线程从哪来、在干啥
 ─────────────────────────────────────────
 - 线程：由 Swift 运行时（和底层 GCD/线程池）管理，你一般不直接创建线程。
 - 主线程：系统只有一条「主线程」，负责跑 UI、主 Run Loop、以及所有标记为 @MainActor 的代码。
 - 工作线程：除了主线程以外的线程，用来跑「没有绑定到 MainActor」的 Task/async 代码。
 - 重要：一条线程可以依次执行很多个不同的 Task（A 跑一点 → await 挂起 → 跑 B → 再回来跑 A）。
     所以「当前这段代码在哪个线程？」可能在不同时刻不一样，取决于运行时调度。

 二、主线程在干啥？
 ─────────────────
 - 主线程永远在跑一个「主 Run Loop」：处理 UI 事件、定时器、绘图等。
 - 所有带 @MainActor 的函数/属性/类，只会在主线程上执行。
 - 当你在主线程上 await 一个非 MainActor 的异步调用时：
     → 当前 Task 挂起，主线程不会被阻塞，可以去处理 UI、别的 MainActor 任务；
     → 被 await 的那段逻辑会在工作线程（或线程池里的某条线程）上执行；
     → 完成后，你的 Task 会被调度继续执行（可能回到主线程，也可能在工作线程，看是否 MainActor）。

 三、await 时「线程」到底在干啥？（避免误解为「阻塞」）
 ─────────────────────────────────────────────────────
 - 你写的：await fetchUserID()
 - 发生的事：
   1. 当前 Task 在「当前这条线程」上执行到 await，进入「挂起」状态。
   2. 这条线程不会傻等，会被运行时拿去执行别的 Task（或做别的事）。
   3. fetchUserID() 的异步工作（例如网络、IO）由系统在别处完成（可能另一条线程，或内核/IO 完成）。
   4. 当 fetchUserID() 完成时，你的 Task 会被重新调度到某条线程上继续执行（可能是同一条，也可能不是）。
 - 所以：await = 「当前任务挂起，让出线程」，不是「当前线程阻塞等待」。

 四、一段代码「在哪个线程」？
 ───────────────────────────
 - 若在 async 函数里、且没有 @MainActor：可能在任意工作线程，运行时决定。
 - 若在 @MainActor 标记的函数/类里：一定在主线程。
 - 若在 Task { } 里且当前已在 MainActor 上下文（例如 SwiftUI body 里）：继承 MainActor，会在主线程。
 - 若用 Task.detached { }：不继承 actor，通常在工作线程。

 小结：你关心的是「任务」和「Actor（主线程 / 非主线程）」，不必数「现在在第几条线程」；
      线程是运行时的实现细节，用来满足「主线程只做 UI / MainActor」「其它任务并行跑」。
 */

// ====================
// async 函数 - Swift 5.5
// ====================
/*
 💡 核心概念：async 关键字标记「可挂起的函数」
 - 这种函数内部可以有「挂起点」(await)，执行到 await 时任务会挂起，线程去干别的。
 - 调用 async 函数必须在 async 上下文里，并用 await 调用。

 ⚠️ 注意：
 - async 函数只能在：另一个 async 函数内、或 Task { } 闭包内调用。
 - Task.sleep 单位是纳秒；1_000_000_000 = 1 秒。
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
 💡 执行顺序（谁先谁后、在哪儿跑）：
 - 下面 fetchUserInfo() 里：先 await fetchUserID()，等它返回后再 await fetchUserName(id:)。
 - 两次 await 之间是「串行」：同一 Task 内代码顺序执行；但执行 fetchUserID 时，当前任务挂起，
   当前占用的那条线程会被运行时拿去跑别的任务，所以不会「堵死」线程。
 - 总结：顺序写多个 await = 逻辑上串行；线程不阻塞，由运行时复用。
 */
func fetchUserInfo() async {
    print("开始获取用户信息...")

    // 串行执行：先获取 ID，再获取用户名
    let userId = await fetchUserID()
    print("用户ID: \(userId)")

    let userName = await fetchUserName(id: userId)
    print("用户名: \(userName)")
}

/*
 ⚠️ 为什么打印是「顺序的」？—— 顺序输出 ≠ 线程阻塞
 ─────────────────────────────────────────────────────
 - 你看到的：先「开始」→ 再「用户ID」→ 再「用户名」→ 再「执行完毕」，这是对的。
 - 原因：这是「同一个 Task」里的逻辑顺序。这个 Task 的代码就是按这个顺序写的，
   所以打印当然按这个顺序出现。这和「线程有没有阻塞」是两回事。
 - 真正说明「没阻塞」的是：在 await 的 1 秒、0.5 秒里，当前线程可以去执行别的 Task。
   下面用「并发两个任务」来演示：一个在等 fetchUserID，另一个在疯狂打印，
   你会看到两边的输出交错出现 → 说明等的时候线程没闲着，去跑了别的任务。
 */
print("--- fetchUserInfo 开始执行 --- ")
await fetchUserInfo()
print("--- fetchUserInfo 执行完毕 --- ")

// ---------- 演示：await 时线程没阻塞（两个任务并发，输出会交错）----------
func demoNonBlocking() async {
    print("\n========== 演示：await 期间其他任务在跑（非阻塞）==========")
    let start = ContinuousClock.now

    let userTask = Task {
        print("[用户任务] 开始")
        _ = await fetchUserID()
        print("[用户任务] 拿到 ID")
        _ = await fetchUserName(id: 42)
        print("[用户任务] 完成")
    }
    let heartbeat = Task {
        for i in 1...6 {
            try? await Task.sleep(nanoseconds: 300_000_000)  // 0.3 秒
            print("[其他任务] 仍在运行... (\(i)/6)")
        }
    }

    _ = await userTask.value
    _ = await heartbeat.value
    let elapsed = ContinuousClock.now - start
    // try? await Task.sleep(nanoseconds: 20_000_000_000)
    print("总耗时约 \(elapsed)（若阻塞会 ≥1.5s，且不会看到 [其他任务] 在中间打印）\n")
}
await demoNonBlocking()
print("\n========== 演示结束：await 期间其他任务在跑（非阻塞）==========")
// ====================
// 并行执行 (async let) - Swift 5.5
// ====================
/*
 💡 和「顺序 await」的对比：
 - 顺序 await：先等 user1 完成，再等 user2，再 user3 → 总时间约 1+1+1 秒。
 - async let：user1、user2、user3 三个异步调用「同时开始」，最后由 await 一起等结果 → 总时间约 1 秒。
 - 谁在执行：三个 fetchUserID() 由运行时调度到线程池里的（可能多条）线程上并行执行。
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
print("--- fetchAllUsers 开始执行 --- ")
await fetchAllUsers()
print("--- fetchAllUsers 执行完毕 --- ")

// ====================
// Task - Swift 5.5
// ====================

/*
 🔑 async await 和 Task + await 的区别（常问）
 ─────────────────────────────────────────────
 1) await 一个 async 函数（例如 await fetchUserID()）
    - 你在「当前这个 Task」里挂起，等 fetchUserID() 的结果。
    - 没有新建任务：就是当前任务执行到 await → 挂起 → 等结果 → 恢复继续。
    - 用途：顺序依赖的异步逻辑（先拿 ID，再拿名字）。

 2) 先 Task { } 再 await task.value（例如 let t = Task { ... }; await t.value）
    - 你「新建了一个子 Task」，它和当前代码并发执行；await t.value 是等「那个子任务」完成并拿结果。
    - 用途：需要并发（一边跑 A 一边跑 B，最后一起等）、或需要取消/优先级（通过 Task 句柄 cancel）、或从同步世界「 fire 一个异步任务」再等结果。

 对比小结：
 ┌─────────────────────┬──────────────────────────┬────────────────────────────┐
 │                     │  await async 函数         │  Task { } + await task.value │
 ├─────────────────────┼──────────────────────────┼────────────────────────────┤
 │ 是否新建任务         │  否，当前任务内挂起等待   │  是，新建一个子任务         │
 │ 执行关系             │  串行（等完再往下走）     │  并发（子任务与当前并行）   │
 │ 典型用法             │  顺序异步步骤            │  并发、取消、从同步进异步   │
 └─────────────────────┴──────────────────────────┴────────────────────────────┘
 */

/*
 💡 Task 是什么、在哪个线程跑？
 - Task { }：创建一个「异步任务」。从哪里开始跑、在哪个线程跑，由运行时决定；
   若当前已在 @MainActor 上下文（例如 SwiftUI 的 View 里），则闭包会继承 MainActor，在主线程执行；
   否则一般会在工作线程（线程池里的某条线程）上执行。
 - Task.detached { }：不继承当前 actor/上下文，通常会在工作线程执行，不会自动跑在主线程。
 - 结构化并发：Task 可以再创建子 Task，子任务受父任务生命周期和取消影响。

 优先级（提示调度器，不保证严格顺序）：
 .high / .userInitiated / .medium(默认) / .low / .background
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
print("\n----- 开始 cancellableTask -----")
await cancellableTask()
print("----- 结束 cancellableTask -----")

// ====================
// @MainActor - Swift 5.5（主线程在干啥、何时用）
// ====================
/*
 💡 主线程在干啥？
 - 系统只有一条主线程。它跑：主 Run Loop（UI 事件、触摸、绘图、定时器）+ 所有标记为 @MainActor 的代码。
 - 若主线程被长时间占用（例如大量计算或阻塞），UI 会卡顿。所以耗时工作应放到非 MainActor 的 Task 里，只在需要改 UI 时再切回主线程。

 💡 @MainActor 做什么？
 - 被 @MainActor 标记的函数/属性/类，其代码「只会在主线程上执行」。
 - 用途：UI 更新、访问 UIKit/SwiftUI、和 UI 绑定的 ViewModel 等，都必须主线程，用 @MainActor 保证这一点。

 调用方式：
 - 从「非 MainActor」的 async 代码里调用 @MainActor 函数 → 必须 await，运行时会把这段调用派发到主线程执行。
 - 已经在 MainActor 上下文中（例如 SwiftUI body）→ 可直接调用，不会切线程。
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
 💡 和「线程」的关系：Actor 不绑定到某一条固定线程，但运行时保证「同一时刻只有一个任务在执行该 Actor 的方法」。
 - 对 Actor 的每次方法调用（你写的 await counter.increment()）会排队，在运行时选定的某条线程上串行执行，不会出现多线程同时改 value。
 - 所以：你不需要自己加锁，Actor 内部状态通过方法访问，由编译器/运行时保证线程安全。

 与 Class 对比：Class 多线程访问要自己加锁；Actor 用 await 调用方法，内部串行、自动安全。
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
            print("TaskGroup result \(result)")
        }
        return results
    }
}
print("\n----- 开始 fetchAllData ------")
await fetchAllData()
print("----- 结束 fetchAllData ------")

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
 │ 📝 本节总结（结合「线程」理解）                               │
 ├─────────────────────────────────────────────────────────────┤
 │ • 线程：运行时管理线程池；你写的是 Task/async，不直接管线程。  │
 │ • 主线程：只有一条，跑 UI + 所有 @MainActor 代码；别在上面阻塞。│
 │ • await：挂起当前任务、让出线程，不是阻塞线程。                │
 │ • Task：从同步世界进异步；在 MainActor 上下文里会继承主线程。   │
 │ • @MainActor：强制在主线程执行，用于 UI 和 UI 相关类型。       │
 │ • Actor：共享可变状态时用，内部串行、线程安全，不绑死某条线程。  │
 │ • async let / TaskGroup：逻辑上并行，由运行时调度到多线程。     │
 │ • Sendable：可安全在并发域之间传递的类型。                     │
 └─────────────────────────────────────────────────────────────┘
 */
