// MARK: - 计算属性
// 计算属性不存储值，而是通过 getter 和 setter 计算值

// ====================
// 计算属性基础 - Swift 1.0
// ====================
// 结构体中的计算属性
struct Point {
    /// x 坐标
    var x: Double
    /// y 坐标
    var y: Double
}

struct Size {
    /// 宽度
    var width: Double
    /// 高度
    var height: Double
}

struct Rect {
    /// 原点坐标
    var origin: Point
    /// 尺寸
    var size: Size

    /// 计算属性 - 中心点
    /// 通过 getter 和 setter 计算和设置中心点
    var center: Point {
        // getter - 获取中心点坐标
        get {
            let centerX = origin.x + size.width / 2
            let centerY = origin.y + size.height / 2
            return Point(x: centerX, y: centerY)
        }
        // setter - 设置中心点坐标
        // newValue 是默认的参数名，表示要设置的新值
        set(newCenter) {
            origin.x = newCenter.x - size.width / 2
            origin.y = newCenter.y - size.height / 2
        }
    }

    /// 计算属性 - 面积（只读）
    var area: Double {
        return size.width * size.height
    }
}

// 创建矩形
var square = Rect(origin: Point(x: 0, y: 0),
                  size: Size(width: 10, height: 10))
print("初始中心点: (\(square.center.x), \(square.center.y))")  // (5.0, 5.0)

// 通过 setter 修改中心点
square.center = Point(x: 15, y: 15)
print("新原点: (\(square.origin.x), \(square.origin.y))")  // (10.0, 10.0)
print("新中心点: (\(square.center.x), \(square.center.y))")  // (15.0, 15.0)
print("面积: \(square.area)")  // 100.0

// ====================
// 简化的 Setter 声明 - Swift 1.0
// ====================
// 如果 setter 不需要参数名，可以使用默认的 newValue
struct AlternativeRect {
    var origin: Point
    var size: Size

    var center: Point {
        get {
            return Point(x: origin.x + size.width / 2,
                         y: origin.y + size.height / 2)
        }
        // 使用默认的 newValue 参数名
        set {
            origin.x = newValue.x - size.width / 2
            origin.y = newValue.y - size.height / 2
        }
    }
}

// ====================
// 只读计算属性 - Swift 1.0
// ====================
// 只有 getter，没有 setter
// 可以省略 get 关键字
struct Cuboid {
    /// 宽度
    var width: Double
    /// 高度
    var height: Double
    /// 深度
    var depth: Double

    /// 只读计算属性 - 体积
    /// 省略了 get 关键字
    var volume: Double {
        return width * height * depth
    }

    /// 只读计算属性 - 表面积
    var surfaceArea: Double {
        return 2 * (width * height + width * depth + height * depth)
    }
}

let box = Cuboid(width: 4, height: 3, depth: 2)
print("体积: \(box.volume)")  // 24.0
print("表面积: \(box.surfaceArea)")  // 52.0

// ====================
// 计算属性在类中的使用 - Swift 1.0
// ====================
class Circle {
    /// 半径 - 存储属性
    var radius: Double

    /// 初始化器
    init(radius: Double) {
        self.radius = radius
    }

    /// 计算属性 - 直径
    var diameter: Double {
        get { return radius * 2 }
        set { radius = newValue / 2 }
    }

    /// 计算属性 - 周长（只读）
    var circumference: Double {
        return 2 * Double.pi * radius
    }

    /// 计算属性 - 面积（只读）
    var area: Double {
        return Double.pi * radius * radius
    }
}

let circle = Circle(radius: 5)
print("直径: \(circle.diameter)")  // 10.0
print("周长: \(circle.circumference)")  // 31.4159...
print("面积: \(circle.area)")  // 78.5398...

// 通过 setter 修改
circle.diameter = 20
print("新半径: \(circle.radius)")  // 10.0

// ====================
// 计算属性 vs 方法 - Swift 1.0
// ====================
/*
 计算属性的特点：
 1. 语义上表示对象的特征或状态
 2. 访问时不带括号，更简洁
 3. 适合简单的计算，复杂逻辑建议使用方法
 4. 可以被其他属性观察器监控
 */

struct Temperature {
    /// 摄氏度
    var celsius: Double

    /// 华氏度（计算属性）
    var fahrenheit: Double {
        get { return celsius * 9 / 5 + 32 }
        set { celsius = (newValue - 32) * 5 / 9 }
    }

    /// 开尔文（计算属性）
    var kelvin: Double {
        get { return celsius + 273.15 }
        set { celsius = newValue - 273.15 }
    }

    /// 温度描述
    var description: String {
        return String(format: "%.1f°C / %.1f°F / %.1fK",
                      celsius, fahrenheit, kelvin)
    }
}

var temp = Temperature(celsius: 25)
print(temp.description)  // 25.0°C / 77.0°F / 298.1K

temp.fahrenheit = 100
print("华氏 100° = \(temp.celsius)°C")  // 37.777...°C

// ====================
// 类型计算属性 - Swift 1.0
// ====================
// 使用 static 定义类型计算属性
struct AudioChannel {
    /// 最大电平
    static let thresholdLevel = 10
    /// 当前输入电平总和（类型存储属性）
    static var maxInputLevelForAllChannels = 0

    /// 当前通道的电平
    var currentLevel: Int = 0 {
        // 属性观察器
        didSet {
            if currentLevel > AudioChannel.thresholdLevel {
                // 限制在最大电平
                currentLevel = AudioChannel.thresholdLevel
            }
            if currentLevel > AudioChannel.maxInputLevelForAllChannels {
                // 更新全局最大值
                AudioChannel.maxInputLevelForAllChannels = currentLevel
            }
        }
    }
}

var leftChannel = AudioChannel()
var rightChannel = AudioChannel()

leftChannel.currentLevel = 7
print("左通道电平: \(leftChannel.currentLevel)")  // 7
print("全局最大电平: \(AudioChannel.maxInputLevelForAllChannels)")  // 7

rightChannel.currentLevel = 11
print("右通道电平: \(rightChannel.currentLevel)")  // 10（被限制）
print("全局最大电平: \(AudioChannel.maxInputLevelForAllChannels)")  // 10

// ====================
// 高级计算属性示例 - Swift 1.0
// ====================
class BankAccount {
    /// 账户余额（私有）
    private var _balance: Double = 0

    /// 余额（计算属性，带保护）
    var balance: Double {
        get { return _balance }
        set {
            // 不允许设置负数余额
            _balance = max(0, newValue)
        }
    }

    /// 利率
    var interestRate: Double = 0.05

    /// 利息（只读计算属性）
    var interest: Double {
        return _balance * interestRate
    }

    /// 存款
    func deposit(_ amount: Double) {
        guard amount > 0 else { return }
        _balance += amount
    }

    /// 取款
    func withdraw(_ amount: Double) -> Bool {
        guard amount > 0 && amount <= _balance else { return false }
        _balance -= amount
        return true
    }
}

let account = BankAccount()
account.deposit(1000)
print("余额: \(account.balance)")  // 1000.0
print("利息: \(account.interest)")  // 50.0

account.balance = -500
print("设置负数后余额: \(account.balance)")  // 0.0
