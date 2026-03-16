// MARK: - 结构体 (Struct)
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 结构体                                      │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 结构体是值类型（Value Type）                              │
 │ 2. 赋值/传参时会创建副本（Copy on Write 优化）               │
 │ 3. 自动生成成员初始化器（Memberwise Initializer）            │
 │ 4. 支持属性、方法、下标、协议、扩展                          │
 │                                                             │
 │ ⭐️ 结构体 vs 类的选择：                                      │
 │ 使用结构体当：                                               │
 │ - 主要目的是封装数据                                         │
 │ - 不需要继承                                                 │
 │ - 值语义更合理（复制而非共享）                               │
 │ - 默认值语义提供安全性                                       │
 │                                                             │
 │ 使用类当：                                                   │
 │ - 需要引用语义（共享同一实例）                               │
 │ - 需要继承                                                   │
 │ - 需要 deinit（资源清理）                                    │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 结构体定义 - Swift 1.0
// ====================
/*
 💡 核心概念：使用 struct 关键字定义结构体
 - 属性可以有默认值
 - 自动生成无参数初始化器（当所有属性都有默认值时）
 - 自动生成成员初始化器
 
 ⚠️ 最佳实践：
 - 属性默认使用 var（需要时用 let）
 - 优先使用结构体，只有需要引用语义时才用类
 */
struct Resolution {
    var width = 0
    var height = 0
}

let someResolution = Resolution()
print("Width: \(someResolution.width), Height: \(someResolution.height)")

// 嵌套结构体
struct VideoMode {
    var resolution = Resolution()  // 嵌套另一个结构体
    var interlaced = false
    var frameRate = 0.0
    var name: String?  // 可选属性
}

var someVideoMode = VideoMode()
someVideoMode.resolution.width = 1280
someVideoMode.name = "1080i"

// ====================
// 结构体是值类型 - Swift 1.0
// ====================
/*
 💡 核心概念：值类型（Value Type）
 - 赋值时创建独立副本
 - 修改副本不影响原始值
 - 函数参数默认是值传递
 
 ⚠️ Copy on Write 优化：
 - Swift 使用写时复制技术
 - 只有在真正修改时才复制
 - 大多数情况下性能与引用类型相当
 
 🔍 值类型 vs 引用类型：
 ┌───────────────┬────────────────────┬────────────────────┐
 │     特性      │      值类型        │     引用类型       │
 ├───────────────┼────────────────────┼────────────────────┤
 │  赋值行为     │  复制              │  共享引用          │
 │  let 修饰     │  所有属性不可变    │  属性仍可变        │
 │  线程安全     │  天然安全          │  需要同步          │
 │  内存管理     │  栈分配（通常）    │  堆分配 + ARC      │
 └───────────────┴────────────────────┴────────────────────┘
 */
let hd = Resolution(width: 1920, height: 1080)
var cinema = hd  // 值拷贝，不是引用

cinema.width = 2048
print("cinema width: \(cinema.width)")   // 2048
print("hd width: \(hd.width)")           // 1920（未被修改）

// 结构体作为函数参数也是值传递
func resize(_ resolution: Resolution) -> Resolution {
    var res = resolution  // 创建副本
    res.width = 800
    return res
}

let original = Resolution(width: 1920, height: 1080)
let resized = resize(original)
print("original: \(original.width)")  // 1920
print("resized: \(resized.width)")    // 800

// ====================
// 成员初始化器 - Swift 1.0
// ====================
/*
 💡 核心概念：结构体自动生成成员初始化器
 - 默认提供包含所有属性的初始化器
 - 可以省略有默认值的参数
 
 ⚠️ 注意：
 - 自定义初始化器会覆盖默认的成员初始化器
 - 如需保留默认初始化器，可在 extension 中添加自定义初始化器
 - 类没有自动生成的成员初始化器
 */
let vga = Resolution(width: 640, height: 480)

// 自定义初始化器会覆盖默认的
struct Size {
    var width: Double
    var height: Double

    init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }

    // 便捷初始化器
    init(square side: Double) {
        self.width = side
        self.height = side
    }
}

let rect = Size(width: 10, height: 20)
let square = Size(square: 5)

// ====================
// 结构体的计算属性 - Swift 1.0
// ====================
/*
 💡 核心概念：计算属性不存储值，而是通过 getter/setter 计算
 - get：读取时计算返回值
 - set：设置时执行逻辑（可使用 newValue 默认参数名）
 - 只读计算属性可以省略 get 关键字
 
 ⚠️ 注意：
 - 计算属性必须用 var 声明（因为值是计算得出的）
 - 只读计算属性可以简写为单个表达式
 - setter 可以修改其他属性
 */
struct Point {
    var x: Double
    var y: Double
}

struct Rect {
    var origin: Point
    var size: Size

    // 完整的计算属性（get + set）
    var center: Point {
        get {
            let centerX = origin.x + size.width / 2
            let centerY = origin.y + size.height / 2
            return Point(x: centerX, y: centerY)
        }
        set(newCenter) {
            origin.x = newCenter.x - size.width / 2
            origin.y = newCenter.y - size.height / 2
        }
    }

    // 简化的 setter（使用 newValue 默认参数名）
    var area: Double {
        get { size.width * size.height }
        set {
            let side = Foundation.sqrt(newValue)
            size = Size(width: side, height: side)
        }
    }

    // 只读计算属性（简写形式）
    var isSquare: Bool {
        return size.width == size.height
    }
}

var squareRect = Rect(origin: Point(x: 0, y: 0), size: Size(width: 10, height: 10))
print("Center: (\(squareRect.center.x), \(squareRect.center.y))")
squareRect.center = Point(x: 15, y: 15)
print("New origin: (\(squareRect.origin.x), \(squareRect.origin.y))")

// ====================
// 属性观察器 - Swift 1.0
// ====================
/*
 💡 核心概念：属性观察器监控属性值的变化
 - willSet：值改变前调用（新值：newValue 或自定义名称）
 - didSet：值改变后调用（旧值：oldValue 或自定义名称）
 
 ⚠️ 注意：
 - willSet 和 didSet 不会在初始化时触发
 - 在 didSet 中修改属性不会再次触发观察器
 - 不能与 setter 同时使用
 
 📝 使用场景：
 - 数据验证
 - 状态同步
 - 日志记录
 - UI 更新
 */
struct StepCounter {
    var totalSteps: Int = 0 {
        willSet(newTotalSteps) {
            print("About to set totalSteps to \(newTotalSteps)")
        }
        didSet {
            if totalSteps > oldValue {
                print("Added \(totalSteps - oldValue) steps")
            }
        }
    }
}

var stepCounter = StepCounter()
stepCounter.totalSteps = 200
stepCounter.totalSteps = 360

// ====================
// 结构体的方法 - Swift 1.0
// ====================
/*
 💡 核心概念：结构体可以有实例方法和类型方法
 - 实例方法：操作实例的属性
 - 类型方法：用 static 修饰，操作类型级别的数据
 - mutating 方法：允许修改结构体自身的值
 
 ⚠️ mutating 关键字：
 - 结构体和枚举是值类型，默认方法不能修改 self
 - 使用 mutating 标记可以修改属性或 self
 - 调用 mutating 方法时，结构体会被复制后替换（Copy on Write）
 */
struct Counter {
    var count: Int = 0

    // mutating 实例方法（修改属性）
    mutating func increment() {
        count += 1
    }

    mutating func increment(by amount: Int) {
        count += amount
    }

    mutating func reset() {
        count = 0
    }

    // 类型方法（static 修饰）
    static func description() -> String {
        return "A counter struct"
    }
}

var counter = Counter()
counter.increment()
counter.increment(by: 5)
print(counter.count)  // 6

// mutating 方法修改 self（枚举示例）
enum TriStateSwitch {
    case off, low, high
    mutating func next() {
        switch self {
        case .off:
            self = .low  // 直接修改 self
        case .low:
            self = .high
        case .high:
            self = .off
        }
    }
}

var ovenLight = TriStateSwitch.low
ovenLight.next()  // ovenLight 现在是 .high

// ====================
// 下标 (Subscript) - Swift 1.0
// ====================
/*
 💡 核心概念：下标允许使用 [] 语法访问类型成员
 - subscript 关键字定义
 - 可以有 getter 和 setter
 - 可以有多个参数
 - 可以重载（不同参数类型）
 
 ⚠️ 使用场景：
 - 集合类型访问（Array, Dictionary）
 - 矩阵/二维数组
 - 自定义数据结构
 
 📝 语法：
 subscript(index: Int) -> Int {
     get { ... }
     set { ... }  // 可选
 }
 */
struct TimesTable {
    let multiplier: Int

    // 只读下标
    subscript(index: Int) -> Int {
        return multiplier * index
    }
}

let threeTimesTable = TimesTable(multiplier: 3)
print("six times three is \(threeTimesTable[6])")  // 18

// 多参数下标（矩阵示例）
struct Matrix {
    let rows: Int, columns: Int
    var grid: [Double]

    init(rows: Int, columns: Int) {
        self.rows = rows
        self.columns = columns
        grid = Array(repeating: 0.0, count: rows * columns)
    }

    // 双参数下标（行和列）
    subscript(row: Int, column: Int) -> Double {
        get {
            return grid[(row * columns) + column]
        }
        set {
            grid[(row * columns) + column] = newValue
        }
    }
}

var matrix = Matrix(rows: 2, columns: 2)
matrix[0, 1] = 1.5
matrix[1, 0] = 3.2
print("matrix[0, 1] = \(matrix[0, 1])")  // 1.5

// ====================
// 结构体与协议 - Swift 1.0
// ====================
/*
 💡 核心概念：结构体可以遵循协议
 - 协议定义属性和方法的蓝图
 - 结构体必须实现协议要求的所有成员
 - 结合协议使用可以实现多态
 */
protocol FullyNamed {
    var fullName: String { get }
}

struct Person: FullyNamed {
    var firstName: String
    var lastName: String

    var fullName: String {
        return "\(firstName) \(lastName)"
    }
}

let john = Person(firstName: "John", lastName: "Appleseed")
print(john.fullName)  // "John Appleseed"

// ====================
// 结构体与扩展 - Swift 1.0
// ====================
/*
 💡 核心概念：扩展可以为已有类型添加新功能
 - 添加计算属性（不能添加存储属性）
 - 添加方法
 - 添加初始化器
 - 遵循协议
 
 ⚠️ 注意：
 - 扩展不能覆盖已有功能
 - 扩展添加的初始化器不会覆盖默认的成员初始化器
 */
import Foundation

extension Size {
    // 添加计算属性
    var diagonal: Double {
        return Foundation.sqrt(width * width + height * height)
    }

    // 添加初始化器
    init(side: Double) {
        self.init(width: side, height: side)
    }
}

let screen = Size(width: 1920, height: 1080)
print("Diagonal: \(screen.diagonal)")

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 结构体是值类型，赋值时创建副本                             │
 │ ✅ 自动生成成员初始化器                                      │
 │ ✅ 计算属性：get/set 访问器                                   │
 │ ✅ 属性观察器：willSet/didSet 监控变化                        │
 │ ✅ mutating 方法：允许修改结构体自身                          │
 │ ✅ 下标：使用 [] 语法访问成员                                 │
 │ ✅ 扩展：为已有类型添加功能                                   │
 │                                                             │
 │ 🔍 结构体 vs 类：                                            │
 │   - 结构体：值类型，无继承，无 deinit，更安全                  │
 │   - 类：引用类型，支持继承，有 deinit，共享状态                │
 └─────────────────────────────────────────────────────────────┘
 */
