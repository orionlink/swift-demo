// MARK: - 枚举基础
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 枚举                                        │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 枚举是一等公民（first-class type）                        │
 │ 2. 支持计算属性、实例方法、构造器、扩展、协议                 │
 │ 3. 支持：关联值、原始值、递归枚举                            │
 │                                                             │
 │ ⭐️ Swift 枚举 vs 其他语言：                                  │
 │ - C/ObjC：枚举只是整数值的别名                               │
 │ - Swift：枚举是完整的类型，功能强大                          │
 │                                                             │
 │ 📝 使用场景：                                                │
 │ - 有限状态机                                                │
 │ - 错误类型定义                                              │
 │ - UI 状态管理                                               │
 │ - 网络请求结果                                              │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 枚举语法 - Swift 1.0
// ====================
/*
 💡 核心概念：使用 enum 关键字定义枚举
 - case 关键字定义新的枚举成员
 - 多个成员可以写在一行，用逗号分隔
 - 成员名使用小驼峰命名法
 
 ⚠️ 注意：
 - Swift 枚举成员不会默认赋值为 0, 1, 2...
 - 每个 case 都是一个完整的值
 */
enum CompassPoint {
    case north
    case south
    case east
    case west
}

// 简写：多个 case 在一行
enum Planet {
    case mercury, venus, earth, mars, jupiter, saturn, uranus, neptune
}

// 使用枚举
var directionToHead = CompassPoint.west
// 💡 类型推断：一旦声明为某个枚举类型，可以使用点语法简写
directionToHead = .east  // 类型已知时可简写

// ====================
// switch 匹配枚举 - Swift 1.0
// ====================
/*
 💡 核心概念：使用 switch 匹配枚举值
 - Swift 的 switch 必须穷尽所有情况
 - 枚举的 case 数量固定，可以完全覆盖
 
 ⚠️ 注意：
 - 如果覆盖所有 case，不需要 default
 - 如果不覆盖所有 case，必须有 default
 - 这种设计可以在添加新 case 时获得编译器警告
 */
directionToHead = .south
switch directionToHead {
case .north:
    print("Lots of planets have a north")
case .south:
    print("Watch out for penguins")
case .east:
    print("Where the sun rises")
case .west:
    print("Where the skies are blue")
}
// 不需要 default，因为 case 已穷尽

let somePlanet = Planet.earth
switch somePlanet {
case .earth:
    print("Mostly harmless")
default:
    print("Not a safe place for humans")
}

// ====================
// 遍历枚举 case - Swift 4.2
// ====================
/*
 💡 核心概念：CaseIterable 协议
 - 遵循 CaseIterable 协议可自动生成 allCases 属性
 - allCases 返回包含所有 case 的集合
 - 仅适用于没有关联值的枚举
 
 ⚠️ 注意：
 - 有关联值的枚举需要手动实现 allCases
 - SwiftUI 中常用此特性创建 Picker 的选项
 */
enum Beverage: CaseIterable {
    case coffee, tea, juice
}

for beverage in Beverage.allCases {
    print(beverage)
}
print("Total beverages: \(Beverage.allCases.count)")

// ====================
// 关联值 - Swift 1.0
// ====================
/*
 💡 核心概念：枚举 case 可以存储不同类型的关联值
 - 每个 case 可以有不同类型和数量的关联值
 - 类似于"标签联合"（Tagged Union）或"变体"（Variant）
 - 关联值在创建实例时设置
 
 ⚠️ 注意：
 - 同一个枚举的不同 case 可以有完全不同类型的关联值
 - 关联值是可变的（可以用 var 声明后重新赋值）
 
 📝 使用场景：
 - 网络请求结果：success(Data), error(Error)
 - 用户状态：online, offline(lastSeen: Date), busy(until: Date)
 */
enum Barcode {
    case upc(Int, Int, Int, Int)  // 4 个 Int 类型的关联值
    case qrCode(String)           // 1 个 String 类型的关联值
}

var productBarcode = Barcode.upc(8, 85909, 51226, 3)
productBarcode = .qrCode("ABCDEFGHIJKLMNOP")  // 可以改变为不同类型的 case

// 提取关联值（switch 匹配）
switch productBarcode {
case .upc(let numberSystem, let manufacturer, let product, let check):
    print("UPC: \(numberSystem), \(manufacturer), \(product), \(check).")
case .qrCode(let productCode):
    print("QR code: \(productCode).")
}

// 简化写法（let 提取所有关联值）
switch productBarcode {
case let .upc(numberSystem, manufacturer, product, check):
    print("UPC: \(numberSystem), \(manufacturer), \(product), \(check).")
case let .qrCode(productCode):
    print("QR code: \(productCode).")
}

// ====================
// 原始值 - Swift 1.0
// ====================
/*
 💡 核心概念：枚举 case 可以有预填充的默认值
 - 所有 case 的原始值必须是相同类型
 - 原始值在定义时就确定，不可变
 - 支持隐式赋值（Int 自动递增，String 使用 case 名）
 
 🔍 原始值 vs 关联值：
 ┌─────────────────┬────────────────────────────────────────┐
 │     特性        │  原始值          │     关联值          │
 ├─────────────────┼─────────────────┼────────────────────┤
 │  定义时机       │  定义时确定      │  创建实例时设置     │
 │  类型           │  必须相同        │  可以不同          │
 │  可变性         │  不可变          │  可变              │
 │  用途           │  标识/默认值     │  存储实例数据       │
 └─────────────────┴─────────────────┴────────────────────┘
 */
enum ASCIIControlCharacter: Character {
    case tab = "\t"
    case lineFeed = "\n"
    case carriageReturn = "\r"
}

// 隐式原始值 - Int 类型
enum Planet2: Int {
    case mercury = 1, venus, earth, mars, jupiter, saturn, uranus, neptune
    // venus = 2, earth = 3, ... 自动递增
}

// 隐式原始值 - String 类型
enum CompassPoint2: String {
    case north, south, east, west
    // 原始值分别是 "north", "south", "east", "west"（使用 case 名）
}

let earthsOrder = Planet2.earth.rawValue  // 3
let sunsetDirection = CompassPoint2.west.rawValue  // "west"

// 从原始值初始化（可失败构造器）
/*
 💡 核心概念：从原始值创建枚举实例
 - 使用 init(rawValue:) 初始化器
 - 返回可选值，因为原始值可能不存在对应的 case
 - 常用于解析外部数据（JSON、数据库等）
 */
let possiblePlanet = Planet2(rawValue: 7)  // uranus（可选值）
let positionToFind = 11
if let somePlanet = Planet2(rawValue: positionToFind) {
    switch somePlanet {
    case .earth:
        print("Mostly harmless")
    default:
        print("Not a safe place for humans")
    }
} else {
    print("There isn't a planet at position \(positionToFind)")
}

// ====================
// 递归枚举 - Swift 1.0
// ====================
/*
 💡 核心概念：递归枚举的 case 关联值是枚举自身
 - 使用 indirect 关键字标记
 - 可以标记单个 case 或整个枚举
 - 常用于表示树形结构、表达式等
 
 ⚠️ 使用场景：
 - 表达式解析：数字、加法、乘法...
 - 树形数据结构：叶子节点、分支节点
 - JSON 数据结构
 
 🔍 两种写法：
 1. 在特定 case 前加 indirect
 2. 在 enum 前加 indirect（所有 case 都可递归）
 */

// 方式1：标记单个 case
/*
enum ArithmeticExpression {
    case number(Int)
    indirect case addition(ArithmeticExpression, ArithmeticExpression)
    indirect case multiplication(ArithmeticExpression, ArithmeticExpression)
}
*/

// 方式2：标记整个枚举
indirect enum ArithmeticExpression {
    case number(Int)
    case addition(ArithmeticExpression, ArithmeticExpression)
    case multiplication(ArithmeticExpression, ArithmeticExpression)
}

let five = ArithmeticExpression.number(5)
let four = ArithmeticExpression.number(4)
let sum = ArithmeticExpression.addition(five, four)
let product = ArithmeticExpression.multiplication(sum, ArithmeticExpression.number(2))

// 递归函数处理递归枚举
func evaluate(_ expression: ArithmeticExpression) -> Int {
    switch expression {
    case let .number(value):
        return value
    case let .addition(left, right):
        return evaluate(left) + evaluate(right)
    case let .multiplication(left, right):
        return evaluate(left) * evaluate(right)
    }
}

print(evaluate(product))  // (5 + 4) * 2 = 18

// 泛型递归枚举示例
indirect enum Tree<T> {
    case leaf(T)
    case node(Tree, Tree)
}

// ====================
// 枚举的属性和方法 - Swift 1.0
// ====================
/*
 💡 核心概念：枚举支持计算属性和方法
 - 计算属性：基于当前值计算结果
 - 实例方法：提供与枚举相关的功能
 - mutating 方法：修改 self 的值
 - 静态方法：类型级别的方法
 
 ⚠️ 注意：
 - 枚举不能有存储属性（除了关联值）
 - mutating 方法将 self 替换为新值
 */
enum LightSwitch {
    case off, low, high

    // 计算属性
    var description: String {
        switch self {
        case .off: return "Off"
        case .low: return "Low"
        case .high: return "High"
        }
    }

    // 实例方法（返回新值）
    func next() -> LightSwitch {
        switch self {
        case .off: return .low
        case .low: return .high
        case .high: return .off
        }
    }

    // mutating 方法（修改 self）
    mutating func toggle() {
        self = self.next()
    }
}

var light = LightSwitch.low
print(light.description)  // "Low"
light.toggle()
print(light.description)  // "High"

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 枚举是一等公民，支持属性、方法、构造器、协议                │
 │ ✅ 关联值：每个 case 可以携带不同类型的数据                   │
 │ ✅ 原始值：case 有预定义的默认值（Int/String/Character）      │
 │ ✅ CaseIterable 协议：提供 allCases 遍历所有 case             │
 │ ✅ indirect 关键字：定义递归枚举                              │
 │ ✅ mutating 方法：允许修改枚举实例的值                         │
 │                                                             │
 │ 🔍 原始值 vs 关联值：                                        │
 │   - 原始值：定义时确定，不可变，用于标识                      │
 │   - 关联值：创建时设置，可变，用于存储数据                    │
 └─────────────────────────────────────────────────────────────┘
 */
