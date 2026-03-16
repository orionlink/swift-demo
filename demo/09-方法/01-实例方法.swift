// MARK: - 实例方法
// 实例方法是属于特定类、结构体或枚举实例的函数

// ====================
// 实例方法基础 - Swift 1.0
// ====================
/// 计数器类 - 演示实例方法
class Counter {
    /// 计数值
    var count = 0

    /// 增加计数 - 实例方法
    func increment() {
        count += 1
    }

    /// 增加指定数量 - 带参数的实例方法
    func increment(by amount: Int) {
        count += amount
    }

    /// 重置计数
    func reset() {
        count = 0
    }

    /// 获取当前计数 - 带返回值的实例方法
    func getCount() -> Int {
        return count
    }

    /// 打印状态
    func printStatus() {
        print("当前计数: \(count)")
    }
}

// 使用实例方法
let counter = Counter()
counter.increment()           // count = 1
counter.increment(by: 5)      // count = 6
counter.printStatus()         // 打印 "当前计数: 6"
print("计数: \(counter.getCount())")  // 6

// ====================
// 方法的参数名称 - Swift 1.0
// ====================
// 方法的参数可以有内部名和外部名

class MathOperations {
    /// 计算两数之和
    /// - Parameter a: 第一个数
    /// - Parameter b: 第二个数
    func add(_ a: Int, to b: Int) -> Int {
        // a 是内部名（调用时省略）
        // to 是外部名（调用时使用）
        return a + b
    }

    /// 重复打印字符串
    func repeatPrint(_ string: String, times: Int) {
        // 第一个参数默认省略外部名
        // 第二个及之后的参数默认使用内部名作为外部名
        for _ in 0..<times {
            print(string)
        }
    }

    /// 计算幂
    func power(base: Int, exponent: Int) -> Int {
        // 两个参数都有外部名
        var result = 1
        for _ in 0..<exponent {
            result *= base
        }
        return result
    }
}

let math = MathOperations()
math.add(5, to: 3)            // 8
math.repeatPrint("Hello", times: 3)
math.power(base: 2, exponent: 10)  // 1024

// ====================
// 结构体中的实例方法 - Swift 1.0
// ====================
struct Point {
    var x: Double
    var y: Double

    /// 计算到原点的距离
    func distanceFromOrigin() -> Double {
        return (x * x + y * y).squareRoot()
    }

    /// 移动到新位置
    mutating func moveTo(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    /// 移动指定偏移量
    mutating func moveBy(dx: Double, dy: Double) {
        x += dx
        y += dy
    }

    /// 返回移动后的新点（不修改原点）
    func movedBy(dx: Double, dy: Double) -> Point {
        return Point(x: x + dx, y: y + dy)
    }

    /// 打印坐标
    func printCoordinates() {
        print("Point(\(x), \(y))")
    }
}

var point = Point(x: 3, y: 4)
print("距离原点: \(point.distanceFromOrigin())")  // 5.0

point.moveBy(dx: 1, dy: 1)
point.printCoordinates()  // Point(4.0, 5.0)

let newPoint = point.movedBy(dx: 2, dy: 2)
newPoint.printCoordinates()  // Point(6.0, 7.0)
point.printCoordinates()     // Point(4.0, 5.0) - 原点未变

// ====================
// mutating 方法 - Swift 1.0
// ====================
// 值类型（结构体、枚举）的方法如果修改属性，必须标记 mutating

struct Rectangle {
    var width: Double
    var height: Double

    /// 缩放矩形 - mutating 方法修改属性
    mutating func scale(by factor: Double) {
        width *= factor
        height *= factor
    }

    /// 调整大小
    mutating func resize(to newWidth: Double, _ newHeight: Double) {
        width = newWidth
        height = newHeight
    }

    /// 计算面积
    func area() -> Double {
        return width * height
    }
}

var rect = Rectangle(width: 10, height: 20)
rect.scale(by: 2)
print("缩放后: \(rect.width) x \(rect.height)")  // 20.0 x 40.0

// 常量结构体不能调用 mutating 方法
// let constantRect = Rectangle(width: 10, height: 20)
// constantRect.scale(by: 2)  // ❌ 编译错误

// ====================
// 在 mutating 方法中赋值 self - Swift 1.0
// ====================
// mutating 方法可以给 self 赋一个全新的值

struct TriStateSwitch {
    case off, low, high

    /// 切换到下一个状态
    mutating func next() {
        switch self {
        case .off:
            self = .low
        case .low:
            self = .high
        case .high:
            self = .off
        }
    }

    /// 获取状态描述
    func description() -> String {
        switch self {
        case .off: return "关闭"
        case .low: return "低"
        case .high: return "高"
        }
    }
}

var ovenLight = TriStateSwitch.low
print("当前状态: \(ovenLight.description())")  // 低
ovenLight.next()
print("切换后状态: \(ovenLight.description())")  // 高

// ====================
// 枚举的 mutating 方法 - Swift 1.0
// ====================
enum TrafficLight {
    case red, yellow, green

    /// 切换到下一个灯
    mutating func change() {
        switch self {
        case .red:
            self = .green
        case .green:
            self = .yellow
        case .yellow:
            self = .red
        }
    }

    /// 获取等待时间（秒）
    func waitTime() -> Int {
        switch self {
        case .red: return 30
        case .yellow: return 5
        case .green: return 25
        }
    }

    /// 是否可以通行
    func canGo() -> Bool {
        return self == .green
    }
}

var trafficLight = TrafficLight.red
print("红灯等待: \(trafficLight.waitTime())秒")
trafficLight.change()
print("绿灯可以通行: \(trafficLight.canGo())")

// ====================
// self 属性 - Swift 1.0
// ====================
// self 指代实例本身

class Person {
    var name: String
    var age: Int

    init(name: String, age: Int) {
        // 使用 self 区分参数和属性
        self.name = name
        self.age = age
    }

    func introduce() -> String {
        return "我是 \(self.name)，今年 \(self.age) 岁"
    }

    func haveBirthday() {
        self.age += 1
        print("\(self.name) 过生日了！现在 \(self.age) 岁")
    }

    func compareAge(with other: Person) -> String {
        if self.age > other.age {
            return "\(self.name) 比 \(other.name) 大"
        } else if self.age < other.age {
            return "\(self.name) 比 \(other.name) 小"
        } else {
            return "\(self.name) 和 \(other.name) 同岁"
        }
    }
}

let alice = Person(name: "Alice", age: 25)
let bob = Person(name: "Bob", age: 30)
print(alice.introduce())
print(alice.compareAge(with: bob))

// ====================
// 实例方法的实际应用 - Swift 1.0
// ====================

/// 购物车类
class ShoppingCart {
    private var items: [String: Double] = [:]

    /// 添加商品
    func addItem(_ name: String, price: Double) {
        items[name] = price
        print("已添加: \(name) - ¥\(price)")
    }

    /// 移除商品
    func removeItem(_ name: String) {
        if let price = items.removeValue(forKey: name) {
            print("已移除: \(name) - ¥\(price)")
        } else {
            print("未找到商品: \(name)")
        }
    }

    /// 计算总价
    func calculateTotal() -> Double {
        return items.values.reduce(0, +)
    }

    /// 打印购物车内容
    func printContents() {
        print("\n=== 购物车 ===")
        for (name, price) in items {
            print("\(name): ¥\(price)")
        }
        print("总计: ¥\(calculateTotal())")
        print("=============\n")
    }

    /// 清空购物车
    func clear() {
        items.removeAll()
        print("购物车已清空")
    }
}

let cart = ShoppingCart()
cart.addItem("iPhone", price: 6999)
cart.addItem("AirPods", price: 1299)
cart.addItem("Case", price: 299)
cart.printContents()
cart.removeItem("Case")
cart.printContents()
