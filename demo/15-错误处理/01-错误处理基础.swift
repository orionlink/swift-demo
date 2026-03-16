// MARK: - 错误处理
// 错误处理是响应和从错误条件中恢复的过程

// ====================
// 错误表示 - Swift 1.0
// ====================
// 使用枚举表示错误，遵循 Error 协议

/// 自动售货机错误
enum VendingMachineError: Error {
    case invalidSelection                    // 无效选择
    case insufficientFunds(coinsNeeded: Int) // 金额不足
    case outOfStock                          // 缺货
}

// ====================
// 抛出错误 - Swift 2.0
// ====================
// 使用 throw 关键字抛出错误

func canThrowErrors() throws {
    // 可能抛出错误的函数
    throw VendingMachineError.insufficientFunds(coinsNeeded: 5)
}

// ====================
// 处理错误 - Swift 2.0
// ====================

/// 商品结构
struct Item {
    var price: Int
    var count: Int
}

/// 自动售货机
class VendingMachine {
    var coinsDeposited = 0
    var inventory = [
        "可乐": Item(price: 5, count: 10),
        "薯片": Item(price: 3, count: 5),
        "水": Item(price: 2, count: 20)
    ]

    /// 购买商品
    func vend(itemNamed name: String) throws {
        guard let item = inventory[name] else {
            throw VendingMachineError.invalidSelection
        }

        guard item.count > 0 else {
            throw VendingMachineError.outOfStock
        }

        guard coinsDeposited >= item.price else {
            throw VendingMachineError.insufficientFunds(coinsNeeded: item.price - coinsDeposited)
        }

        coinsDeposited -= item.price
        inventory[name]?.count -= 1
        print("已售出: \(name)")
    }

    /// 存入硬币
    func deposit(_ coins: Int) {
        coinsDeposited += coins
        print("已存入 \(coins) 枚硬币")
    }
}

// ====================
// do-catch 处理错误 - Swift 2.0
// ====================

let vendingMachine = VendingMachine()
vendingMachine.deposit(3)

do {
    try vendingMachine.vend(itemNamed: "薯片")
    print("购买成功！")
} catch VendingMachineError.invalidSelection {
    print("无效选择")
} catch VendingMachineError.outOfStock {
    print("商品已售罄")
} catch VendingMachineError.insufficientFunds(let coinsNeeded) {
    print("金额不足，还需 \(coinsNeeded) 枚硬币")
} catch {
    print("未知错误: \(error)")
}

// ====================
// try? 转换为可选值 - Swift 2.0
// ====================
// 将错误转换为可选值返回

enum NetworkError: Error {
    case invalidURL
    case noConnection
    case timeout
}

func fetchData(from url: String) throws -> String {
    if url.isEmpty {
        throw NetworkError.invalidURL
    }
    return "来自 \(url) 的数据"
}

// 使用 try? 将结果转换为可选值
let data1 = try? fetchData(from: "https://example.com")
let data2 = try? fetchData(from: "")

print("data1: \(data1 ?? "nil")")  // 来自 https://example.com 的数据
print("data2: \(data2 ?? "nil")")  // nil

// ====================
// try! 强制执行 - Swift 2.0
// ====================
// 当确定不会抛出错误时使用，如果抛出错误会崩溃
// 谨慎使用！

// let data3 = try! fetchData(from: "")  // ❌ 会崩溃
let data3 = try! fetchData(from: "https://api.com")  // ✅
print("data3: \(data3)")

// ====================
// 指定清理操作 - Swift 2.0
// ====================
// 使用 defer 延迟执行代码块

func processFile(filename: String) throws {
    print("打开文件: \(filename)")

    defer {
        print("关闭文件: \(filename)")  // 无论如何都会执行
    }

    if filename.isEmpty {
        throw NetworkError.invalidURL
    }

    print("处理文件内容...")
}

do {
    try processFile(filename: "data.txt")
} catch {
    print("错误: \(error)")
}

// ====================
// 多个 defer 语句 - Swift 2.0
// ====================
// defer 按照逆序执行（后进先出）

func multipleDefers() {
    defer { print("第一个 defer") }
    defer { print("第二个 defer") }
    defer { print("第三个 defer") }
    print("函数体")
}

multipleDefers()
// 输出顺序：函数体 -> 第三个 defer -> 第二个 defer -> 第一个 defer

// ====================
// 错误传播 - Swift 2.0
// ====================
// throws 函数可以将错误传播给调用者

enum FileError: Error {
    case fileNotFound
    case permissionDenied
    case corruptFile
}

func readFile(_ path: String) throws -> String {
    if path.isEmpty {
        throw FileError.fileNotFound
    }
    return "文件内容"
}

func processFile(at path: String) throws {
    let content = try readFile(path)  // 传播错误
    print("处理: \(content)")
}

// ====================
// 实际应用示例 - Swift 2.0
// ====================

/// 用户验证错误
enum ValidationError: Error {
    case emptyUsername
    case emptyPassword
    case passwordTooShort(minLength: Int)
    case invalidEmail
}

/// 用户验证器
struct UserValidator {
    func validate(username: String, password: String, email: String) throws -> Bool {
        guard !username.isEmpty else {
            throw ValidationError.emptyUsername
        }

        guard !password.isEmpty else {
            throw ValidationError.emptyPassword
        }

        guard password.count >= 8 else {
            throw ValidationError.passwordTooShort(minLength: 8)
        }

        guard email.contains("@") else {
            throw ValidationError.invalidEmail
        }

        return true
    }
}

let validator = UserValidator()

do {
    try validator.validate(username: "张三", password: "123456", email: "test@example.com")
    print("验证通过")
} catch ValidationError.emptyUsername {
    print("用户名不能为空")
} catch ValidationError.emptyPassword {
    print("密码不能为空")
} catch ValidationError.passwordTooShort(let minLength) {
    print("密码太短，至少需要 \(minLength) 位")
} catch ValidationError.invalidEmail {
    print("邮箱格式无效")
} catch {
    print("验证失败: \(error)")
}

// ====================
// Result 类型 - Swift 5.0
// ====================
// 使用 Result 类型处理错误

enum APIError: Error {
    case networkError
    case serverError(code: Int)
    case decodingError
}

func fetchUser(id: Int) -> Result<String, APIError> {
    if id <= 0 {
        return .failure(.serverError(code: 400))
    }
    return .success("用户 \(id)")
}

// 处理 Result
let result = fetchUser(id: 1)
switch result {
case .success(let user):
    print("获取成功: \(user)")
case .failure(let error):
    print("获取失败: \(error)")
}

// 使用 get() 方法（可能抛出错误）
do {
    let user = try fetchUser(id: -1).get()
    print(user)
} catch {
    print("错误: \(error)")
}

// ====================
// rethrows - Swift 2.0
// ====================
// rethrows 表示函数只在参数抛出错误时才抛出错误

func process(array: [Int], using transform: (Int) throws -> Int) rethrows -> [Int] {
    var result: [Int] = []
    for item in array {
        result.append(try transform(item))
    }
    return result
}

// 使用不抛出错误的闭包
let doubled = try! process(array: [1, 2, 3]) { $0 * 2 }
print("翻倍: \(doubled)")

// 使用抛出错误的闭包
enum TransformError: Error { case negative }

do {
    let positive = try process(array: [1, -2, 3]) {
        guard $0 >= 0 else { throw TransformError.negative }
        return $0
    }
    print(positive)
} catch {
    print("转换错误: \(error)")
}

print("\n错误处理示例完成")
