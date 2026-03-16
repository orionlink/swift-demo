// MARK: - Swift 6.0 新特性概览
// Swift 6.0 带来的重大更新

// ====================
// 1. 完整的并发数据竞争安全 - Swift 6.0
// ====================
// Swift 6 默认启用严格并发检查
// 所有并发代码在编译时检查数据竞争

// @Sendable 闭包确保安全传递
let sendableClosure: @Sendable (Int) -> Int = { x in
    return x * 2
}

// actor 隔离确保线程安全
actor BankAccount {
    private var balance: Double = 0

    func deposit(_ amount: Double) {
        balance += amount
    }

    func getBalance() -> Double {
        return balance
    }
}

// ====================
// 2. Typed Throws (类型化错误) - Swift 6.0
// ====================
// 函数可以指定具体的错误类型
enum NetworkError: Error {
    case connectionFailed
    case timeout
    case invalidResponse
}

// 指定抛出的错误类型
func fetchData() throws(NetworkError) -> String {
    // ...
    throw .connectionFailed
}

// 使用时可以精确处理
do {
    let data = try fetchData()
    print(data)
} catch .connectionFailed {
    print("Connection failed")
} catch .timeout {
    print("Request timed out")
} catch .invalidResponse {
    print("Invalid response")
}

// 泛型错误类型
func processResult<T: Error>(_ value: String, error: T?) throws(T) -> String {
    if let error = error {
        throw error
    }
    return value
}

// ====================
// 3. 128 位整数支持 - Swift 6.0
// ====================
// 新增 Int128 和 UInt128 类型
let largeSigned: Int128 = 170141183460469231731687303715884105727
let largeUnsigned: UInt128 = 340282366920938463463374607431768211455

print("Int128 max: \(Int128.max)")
print("UInt128 max: \(UInt128.max)")

// 字面量支持
let computed: Int128 = 1_000_000_000_000_000_000_000_000_000_000

// ====================
// 4. consuming 参数 - Swift 5.9/6.0
// ====================
// consuming 表示参数会被消费（所有权转移）
struct Resource {
    var data: [UInt8]

    consuming func process() -> [UInt8] {
        // self 被消费，之后不能再使用
        return data
    }
}

func useResource(_ r: consuming Resource) {
    // r 的所有权被转移到这里
    print("Processing \(r.data.count) bytes")
}

// ====================
// 5. borrowing 参数 - Swift 5.9/6.0
// ====================
// borrowing 表示参数只是借用（不获取所有权）
func printData(_ data: borrowing [UInt8]) {
    // 只是读取，不拥有
    print("Data: \(data.count) bytes")
}

// ====================
// 6. Noncopyable 类型 - Swift 5.9/6.0
// ====================
// ~Copyable 表示类型不能被复制
struct FileHandle2: ~Copyable {
    var descriptor: Int

    consuming func close() {
        // 关闭文件，之后不能再使用
        descriptor = -1
    }

    deinit {
        if descriptor >= 0 {
            // 自动清理
        }
    }
}

// ====================
// 7. 区域安全的并发 - Swift 6.0
// ====================
// 编译器可以分析代码区域的安全性
// 减少不必要的发送检查

// ====================
// 8. 嵌套任务检测 - Swift 6.0
// ====================
// 检测并警告潜在的任务嵌套问题
func processItems() async {
    // Swift 6 会警告这种潜在问题
}

func processItem(_ item: Int) async -> Int {
    return item * 2
}

// ====================
// 9. 改进的 C++ 互操作性 - Swift 6.0
// ====================
// 更好的 C++ 类型映射
// 支持 move-only 类型
// 改进的虚函数处理

// ====================
// 10. Embedded Swift - Swift 6.0
// ====================
// Swift 的嵌入式子集
// 适用于资源受限的环境
// 移除了运行时依赖

// 编译标志: -swift-version 6 -enable-experimental-feature Embedded

// ====================
// 11. 抛出 Never - Swift 6.0
// ====================
// throws(Never) 表示不会抛出错误
func alwaysSucceeds() throws(Never) -> String {
    return "Success"
}

// 可以安全调用（不需要 do-catch）
let result2 = alwaysSucceeds()  // 直接调用，不需要 try

// ====================
// 12. if/switch 表达式改进 - Swift 5.9/6.0
// ====================
let status = if true { "active" } else { "inactive" }

let value = switch 2 {
case 1: "one"
case 2: "two"
default: "other"
}

// ====================
// 13. 宏 (Macros) - Swift 5.9/6.0
// ====================
// 编译时代码生成（需要定义宏模块）
// @freestanding(expression)
// macro stringify<T>(_ value: T) -> (T, String)

// 使用宏示例（需要宏模块支持）
// let (value, text) = #stringify(1 + 2)
// print(text)  // "1 + 2"
// print(value)  // 3

// ====================
// 14. 参数包 (Parameter Packs) - Swift 5.9/6.0
// ====================
// 支持可变泛型参数
func makeTuple<each T>(_ values: repeat each T) -> (repeat each T) {
    return (repeat each values)
}

let tuple = makeTuple(1, "hello", 3.14)
print(tuple)  // (1, "hello", 3.14)

// ====================
// 15. 增强的模式匹配 - Swift 6.0
// ====================
// 改进的枚举模式匹配
enum Result<Success, Failure> {
    case success(Success)
    case failure(Failure)
}

// ====================
// 迁移到 Swift 6
// ====================
/*
 迁移步骤：
 1. 更新到 Xcode 16+
 2. 启用严格并发检查
 3. 修复数据竞争警告
 4. 使用 typed throws 替代通用 Error
 5. 考虑使用 noncopyable 类型优化资源管理
 */

// ====================
// Swift 6 语言模式
// ====================
// 在 Package.swift 或 Build Settings 中设置:
// swift-tools-version: 6.0
// SWIFT_VERSION = 6.0
