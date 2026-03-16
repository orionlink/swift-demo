// MARK: - 类型方法
// 类型方法是定义在类型本身上的方法，而不是实例上的方法

// ====================
// 类型方法基础 - Swift 1.0
// ====================
// 使用 static 关键字定义类型方法
// 类也可以使用 class 关键字定义可被继承的类型方法

/// 数学工具类 - 演示类型方法
struct MathUtility {
    /// PI 常量
    static let pi = 3.14159265359

    /// 计算平方（类型方法）
    static func square(_ number: Double) -> Double {
        return number * number
    }

    /// 计算立方
    static func cube(_ number: Double) -> Double {
        return number * number * number
    }

    /// 计算绝对值
    static func abs(_ number: Double) -> Double {
        return number >= 0 ? number : -number
    }

    /// 计算最大值
    static func max(_ a: Double, _ b: Double) -> Double {
        return a > b ? a : b
    }

    /// 计算最小值
    static func min(_ a: Double, _ b: Double) -> Double {
        return a < b ? a : b
    }
}

// 调用类型方法 - 使用类型名调用，不需要实例
print("PI: \(MathUtility.pi)")
print("5 的平方: \(MathUtility.square(5))")  // 25.0
print("-3 的绝对值: \(MathUtility.abs(-3))")  // 3.0
print("最大值: \(MathUtility.max(10, 20))")   // 20.0

// ====================
// 类的类型方法 - Swift 1.0
// ====================
// 类使用 static 定义不可被子类重写的类型方法
// 类使用 class 定义可被子类重写的类型方法

class Animal {
    /// 所有动物的数量（类型存储属性）
    static var totalCount = 0

    /// 类名（可被重写的类型计算属性）
    class var species: String {
        return "动物"
    }

    /// 增加动物数量（不可重写）
    static func incrementCount() {
        totalCount += 1
    }

    /// 获取动物数量
    static func getCount() -> Int {
        return totalCount
    }

    /// 发出声音（可被重写）
    class func makeSound() -> String {
        return "某种动物声音"
    }

    /// 打印信息
    class func printInfo() {
        print("这是一个 \(species)")
    }
}

class Dog: Animal {
    /// 重写类型计算属性
    override class var species: String {
        return "狗"
    }

    /// 重写类型方法
    override class func makeSound() -> String {
        return "汪汪汪！"
    }
}

class Cat: Animal {
    override class var species: String {
        return "猫"
    }

    override class func makeSound() -> String {
        return "喵喵喵！"
    }
}

// 使用类型方法
Animal.incrementCount()
Animal.incrementCount()
print("动物总数: \(Animal.getCount())")  // 2

print("狗的声音: \(Dog.makeSound())")    // 汪汪汪！
print("猫的声音: \(Cat.makeSound())")    // 喵喵喵！

Animal.printInfo()   // 这是一个 动物
Dog.printInfo()      // 这是一个 狗
Cat.printInfo()      // 这是一个 猫

// ====================
// 类型方法访问实例属性 - Swift 1.0
// ====================
// 类型方法不能访问实例属性或实例方法
// 类型方法只能访问类型属性和类型方法

struct LevelTracker {
    /// 当前最高解锁等级（类型属性）
    static var highestUnlockedLevel = 1

    /// 当前等级（实例属性）
    var currentLevel: Int = 1

    /// 解锁新等级（类型方法）
    static func unlock(_ level: Int) {
        if level > highestUnlockedLevel {
            highestUnlockedLevel = level
        }
    }

    /// 检查等级是否已解锁
    static func isUnlocked(_ level: Int) -> Bool {
        return level <= highestUnlockedLevel
    }

    /// 前进到指定等级（实例方法）
    mutating func advance(to level: Int) -> Bool {
        if LevelTracker.isUnlocked(level) {
            currentLevel = level
            return true
        } else {
            return false
        }
    }
}

// 使用类型方法
LevelTracker.unlock(3)
print("等级 2 是否解锁: \(LevelTracker.isUnlocked(2))")  // true
print("等级 5 是否解锁: \(LevelTracker.isUnlocked(5))")  // false

var playerLevel = LevelTracker()
if playerLevel.advance(to: 3) {
    print("玩家已到达等级 3")
}

// ====================
// 类型方法的实际应用 - Swift 1.0
// ====================

/// 单例模式 - 使用类型方法访问
class DatabaseManager {
    /// 共享实例（类型属性）
    static let shared = DatabaseManager()

    /// 私有初始化器，防止外部创建实例
    private init() {
        print("数据库管理器已初始化")
    }

    /// 连接状态
    private var isConnected = false

    /// 连接数据库
    func connect() {
        isConnected = true
        print("已连接到数据库")
    }

    /// 断开连接
    func disconnect() {
        isConnected = false
        print("已断开数据库连接")
    }

    /// 执行查询
    func query(_ sql: String) -> [String] {
        guard isConnected else {
            print("错误：未连接到数据库")
            return []
        }
        print("执行查询: \(sql)")
        return ["结果1", "结果2"]
    }

    /// 类型方法 - 获取实例
    static func getInstance() -> DatabaseManager {
        return shared
    }
}

// 使用单例
DatabaseManager.shared.connect()
DatabaseManager.shared.query("SELECT * FROM users")
DatabaseManager.shared.disconnect()

/// 工厂模式 - 使用类型方法创建实例
class VehicleFactory {
    /// 车辆类型
    enum VehicleType {
        case car, bike, truck
    }

    /// 创建车辆（类型方法作为工厂方法）
    static func createVehicle(_ type: VehicleType) -> String {
        switch type {
        case .car:
            return "汽车"
        case .bike:
            return "自行车"
        case .truck:
            return "卡车"
        }
    }

    /// 获取所有支持的车辆类型
    static func supportedTypes() -> [String] {
        return ["汽车", "自行车", "卡车"]
    }
}

let car = VehicleFactory.createVehicle(.car)
print("创建了: \(car)")

/// 配置管理器 - 使用类型属性存储配置
struct AppConfig {
    /// API 基础 URL
    static var baseURL = "https://api.example.com"

    /// 超时时间（秒）
    static var timeout: Double = 30.0

    /// 是否启用调试模式
    static var isDebugMode = false

    /// 版本号
    static let version = "1.0.0"

    /// 获取完整配置
    static func getFullConfig() -> String {
        return """
        === 应用配置 ===
        API 地址: \(baseURL)
        超时时间: \(timeout)秒
        调试模式: \(isDebugMode ? "开启" : "关闭")
        版本号: \(version)
        ================
        """
    }

    /// 设置调试模式
    static func setDebugMode(_ enabled: Bool) {
        isDebugMode = enabled
        print("调试模式已\(enabled ? "开启" : "关闭")")
    }
}

print(AppConfig.getFullConfig())
AppConfig.setDebugMode(true)

// ====================
// 类型方法与实例方法的对比 - Swift 1.0
// ====================
/*
 类型方法：
 - 使用类型名调用（如 MathUtility.square(5)）
 - 不能访问实例属性或实例方法
 - 可以访问类型属性和类型方法
 - 用于工具函数、工厂方法、单例等

 实例方法：
 - 使用实例调用（如 counter.increment()）
 - 可以访问实例属性和实例方法
 - 也可以访问类型属性和类型方法
 - 用于操作特定实例的数据
 */

struct Calculator {
    /// 计算次数（类型属性）
    static var calculationCount = 0

    /// 当前值（实例属性）
    var currentValue: Double = 0

    /// 类型方法 - 不依赖实例
    static func add(_ a: Double, _ b: Double) -> Double {
        calculationCount += 1
        return a + b
    }

    /// 实例方法 - 依赖实例状态
    mutating func add(_ value: Double) {
        currentValue += value
        Calculator.calculationCount += 1
    }

    /// 获取总计算次数
    static func getTotalCalculations() -> Int {
        return calculationCount
    }
}

// 使用类型方法
let sum = Calculator.add(5, 3)
print("5 + 3 = \(sum)")
print("总计算次数: \(Calculator.getTotalCalculations())")

// 使用实例方法
var calc = Calculator()
calc.add(10)
print("当前值: \(calc.currentValue)")
print("总计算次数: \(Calculator.getTotalCalculations())")
