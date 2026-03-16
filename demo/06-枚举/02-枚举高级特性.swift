// MARK: - 枚举高级特性
// Swift 枚举的更多高级用法

// ====================
// 枚举与协议 - Swift 1.0
// ====================
protocol Describable {
    var description: String { get }
}

enum Size: Describable {
    case small, medium, large

    var description: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }
}

// ====================
// 枚举作为错误类型 - Swift 2.0
// ====================
enum NetworkError: Error {
    case connectionLost
    case timeout(seconds: Int)
    case invalidResponse(code: Int, message: String)
    case unauthorized(reason: String)
}

func fetchData(from url: String) throws {
    if url.isEmpty {
        throw NetworkError.invalidResponse(code: 400, message: "Bad URL")
    }
    // 模拟网络请求
}

do {
    try fetchData(from: "")
} catch NetworkError.invalidResponse(let code, let message) {
    print("Error \(code): \(message)")
} catch {
    print("Other error: \(error)")
}

// ====================
// 枚举与 Codable - Swift 4.0
// ====================
import Foundation

enum Status: String, Codable {
    case pending = "PENDING"
    case processing = "PROCESSING"
    case completed = "COMPLETED"
    case failed = "FAILED"
}

let status = Status.pending
// 编码和解码示例（需要 Foundation）
// let jsonData = try JSONEncoder().encode(status)
// let decoded = try JSONDecoder().decode(Status.self, from: jsonData)

// 关联值枚举的 Codable
enum Response: Codable {
    case success(data: String)
    case failure(error: String)
}

// ====================
// 枚举与 Equatable/Comparable - Swift 1.0/4.2
// ====================
enum Priority: Int, Comparable {
    case low = 1
    case medium = 2
    case high = 3

    // Comparable 需要实现 < 运算符
    static func < (lhs: Priority, rhs: Priority) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}

let task1 = Priority.medium
let task2 = Priority.high
print(task1 < task2)  // true

// Swift 4.2+ 自动合成 Equatable（如果关联值都遵循 Equatable）
enum Result: Equatable {
    case success(Int)
    case failure(String)
}

// ====================
// 枚举与关联值提取 - Swift 2.0
// ====================
enum Result2<T, E> {
    case success(T)
    case failure(E)
}

let result: Result2<Int, String> = .success(42)

// 使用 if case 提取
if case .success(let value) = result {
    print("Success with value: \(value)")
}

// 使用 guard case
func handle(result: Result2<Int, String>) {
    guard case .success(let value) = result else {
        print("Failed")
        return
    }
    print("Value: \(value)")
}

// 使用 for case
let results: [Result2<Int, String>] = [.success(1), .failure("error"), .success(2)]
for case .success(let value) in results {
    print("Value: \(value)")
}

// ====================
// 枚举作为命名空间 - Swift 1.0
// ====================
enum Constants {
    static let pi = 3.14159
    static let e = 2.71828

    enum API {
        static let baseURL = "https://api.example.com"
        static let timeout: Double = 30
    }
}

print(Constants.pi)
print(Constants.API.baseURL)

// ====================
// 枚举没有 case（作为命名空间） - Swift 1.0
// ====================
enum Math {
    static func square(_ x: Double) -> Double { x * x }
    static func cube(_ x: Double) -> Double { x * x * x }
}

print(Math.square(3))  // 9.0

// ====================
// 枚举与泛型 - Swift 1.0
// ====================
enum Optional<Wrapped> {
    case none
    case some(Wrapped)
}

enum Result3<Success, Failure: Error> {
    case success(Success)
    case failure(Failure)
}

// ====================
// 枚举模式匹配高级用法 - Swift 1.0
// ====================
typealias MyData = [UInt8]  // 简化示例

enum ApiResponse {
    case data(MyData)
    case error(Int)
    case loading
}

let responses: [ApiResponse] = [
    .loading,
    .data([1, 2, 3]),
    .error(404),
    .data([4, 5, 6])
]

// 过滤特定 case
let errors = responses.filter { if case .error = $0 { return true }; return false }

// 使用 contains
let hasError = responses.contains { if case .error = $0 { return true }; return false }

// ====================
// 枚举与 @unknown default - Swift 5.0
// ====================
enum FutureEnum {
    case known1, known2
    // 未来可能添加更多 case
}

func handle(_ value: FutureEnum) {
    switch value {
    case .known1:
        print("Known 1")
    case .known2:
        print("Known 2")
    @unknown default:
        print("Future case")
    }
}

// ====================
// 枚举与 Result 类型 - Swift 5.0
// ====================
// Swift 标准库内置 Result<Success, Failure: Error>
enum NetworkError2: Error {
    case disconnected
    case timedOut
}

// 使用 Swift 内置的 Result 类型
func fetchUser(id: Int) -> Swift.Result<String, NetworkError2> {
    if id > 0 {
        return .success("User \(id)")
    } else {
        return .failure(.disconnected)
    }
}

let userResult = fetchUser(id: 1)
switch userResult {
case .success(let user):
    print("User: \(user)")
case .failure(let error):
    print("Error: \(error)")
}

// 使用 get() 方法获取值（可能抛出）
let user = try? userResult.get()
