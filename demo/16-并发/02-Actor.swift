// MARK: - Actor 高级用法
// Swift Actor 的深入使用

// ====================
// Actor 基础回顾 - Swift 5.5
// ====================
actor TemperatureSensor {
    private(set) var currentTemperature: Double = 20.0

    func update(to newTemperature: Double) {
        currentTemperature = newTemperature
    }

    func celsius() -> Double {
        return currentTemperature
    }

    func fahrenheit() -> Double {
        return currentTemperature * 9 / 5 + 32
    }
}

// ====================
// Actor 与协议 - Swift 5.5
// ====================
protocol Sensor {
    var reading: Double { get async }
    func reset() async
}

actor HumiditySensor: Sensor {
    private var _reading: Double = 0

    var reading: Double {
        get async { _reading }
    }

    func reset() async {
        _reading = 0
    }

    func update(to value: Double) {
        _reading = value
    }
}

// ====================
// Actor 隔离边界 - Swift 5.5
// ====================
actor DataCache {
    // 存储的数据
    private var cache: [String: Data] = [:]

    // 获取数据
    func get(_ key: String) -> Data? {
        return cache[key]
    }

    // 设置数据
    func set(_ key: String, value: Data) {
        cache[key] = value
    }

    // 清空缓存
    func clear() {
        cache.removeAll()
    }

    // 获取所有键
    func keys() -> [String] {
        return Array(cache.keys)
    }
}

// 简化 Data 类型
typealias Data = [UInt8]

// ====================
// Actor 同步访问 - Swift 5.5
// ====================
actor SafeCounter {
    private var count = 0

    func increment() -> Int {
        count += 1
        return count
    }

    func decrement() -> Int {
        count -= 1
        return count
    }

    func getValue() -> Int {
        return count
    }
}

func testSafeCounter() async {
    let counter = SafeCounter()

    // 并发访问是安全的
    async let t1 = counter.increment()
    async let t2 = counter.increment()
    async let t3 = counter.increment()

    let _ = await [t1, t2, t3]
    let final = await counter.getValue()
    print("最终计数: \(final)")  // 3
}

// ====================
// nonisolated - Swift 5.5
// ====================
actor Configuration {
    let version: String = "1.0.0"
    let buildNumber: Int = 100

    private var settings: [String: String] = [:]

    // nonisolated 属性可以在任何地方同步访问
    nonisolated var appVersion: String {
        return "v\(version) (\(buildNumber))"
    }

    // nonisolated 函数
    nonisolated func getDescription() -> String {
        return "App Configuration"
    }

    // 普通方法需要 await
    func getSetting(_ key: String) -> String? {
        return settings[key]
    }

    func setSetting(_ key: String, value: String) {
        settings[key] = value
    }
}

// ====================
// Actor 初始化 - Swift 5.5
// ====================
actor DatabaseConnection {
    let host: String
    let port: Int
    private var isConnected: Bool = false

    init(host: String, port: Int) {
        self.host = host
        self.port = port
        // 初始化时可以同步设置属性
    }

    func connect() async throws {
        // 异步连接
        isConnected = true
    }

    func disconnect() {
        isConnected = false
    }
}

// ====================
// Actor 与 Sendable - Swift 5.5/6.0
// ====================
// Actor 本身隐式遵循 Sendable
actor SharedState: Sendable {
    private var state: Int = 0

    func getState() -> Int { state }
    func setState(_ value: Int) { state = value }
}

// 可以安全地跨 actor 传递
func transferActor() async {
    let shared = SharedState()
    await useSharedState(shared)
}

func useSharedState(_ actor: SharedState) async {
    await actor.setState(42)
}

// ====================
// Actor 继承 - 不支持
// ====================
// 注意：Actor 不支持继承
// 可以使用组合代替

protocol ActorService {
    func perform() async
}

actor ServiceComposite {
    private let service1: any ActorService
    private let service2: any ActorService

    init(service1: some ActorService, service2: some ActorService) {
        self.service1 = service1
        self.service2 = service2
    }

    func performAll() async {
        await service1.perform()
        await service2.perform()
    }
}

// ====================
// GlobalActor - Swift 5.5
// ====================
// 自定义全局 Actor
@globalActor
actor CustomActor {
    static let shared = CustomActor()
}

// 使用自定义 Actor
@CustomActor
func customIsolatedFunction() {
    print("在 CustomActor 隔离中执行")
}

@CustomActor
class CustomIsolatedClass {
    var data: String = ""

    func update() {
        data = "updated"
    }
}

// ====================
// Actor 和 main actor 的区别 - Swift 5.5
// ====================
/*
 MainActor:
 - 用于 UI 相关代码
 - 在主线程执行
 - 使用 @MainActor 标记

 自定义 Actor:
 - 用于后台数据处理
 - 线程由系统调度
 - 使用 actor 关键字定义
 */

// ====================
// Swift 6.0 中的 Actor 改进
// ====================
// Swift 6.0 提供更严格的 actor 隔离检查
// 更好的区域分析减少不必要的 await

actor ImprovedActor {
    private var data: [String: Int] = [:]

    // Swift 6.0 可以更好地分析这种情况
    func batchUpdate(_ keys: [String], value: Int) {
        for key in keys {
            data[key] = value
        }
    }
}
