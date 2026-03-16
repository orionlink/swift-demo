// MARK: - 协议基础
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 协议 (Protocol)                             │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 协议定义方法和属性的蓝图（接口）                           │
 │ 2. 可以被类、结构体、枚举遵循                                 │
 │ 3. 支持默认实现（通过扩展）                                   │
 │ 4. 支持关联类型、条件遵循                                     │
 │                                                             │
 │ ⭐️ 协议 vs 继承：                                            │
 │ - 继承：单继承，强耦合，共享实现                              │
 │ - 协议：多遵循，松耦合，只定义接口                            │
 │                                                             │
 │ ⚠️ 重要概念：                                                │
 │ - 协议是类型：可以作为变量、参数、返回值类型                   │
 │ - 协议组合：& 符号组合多个协议                                │
 │ - 协议扩展：提供默认实现                                      │
 │                                                             │
 │ 📝 常见协议：                                                │
 │ - Equatable, Hashable, Comparable（标准库）                  │
 │ - Codable（序列化）                                          │
 │ - CustomStringConvertible（自定义描述）                      │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 协议语法 - Swift 1.0
// ====================
/*
 💡 核心概念：使用 protocol 定义协议
 - 定义属性和方法的要求
 - 不提供实现（除非使用扩展）
 - 类型使用 : 遵循协议
 
 ⚠️ 属性要求：
 - { get }：只读属性
 - { get set }：可读可写属性
 - static：类型属性
 */
protocol SomeProtocol {
    var mustBeSettable: Int { get set }  // 可读可写
    var doesNotNeedToBeSettable: Int { get }  // 只读
}

protocol AnotherProtocol {
    static var someTypeProperty: Int { get set }  // 类型属性
}

// 遵循协议
struct SomeStructure: SomeProtocol, AnotherProtocol {
    var mustBeSettable: Int
    let doesNotNeedToBeSettable: Int  // let 也满足 { get } 要求

    static var someTypeProperty: Int = 0
}

// ====================
// 属性要求 - Swift 1.0
// ====================
/*
 💡 核心概念：协议可以要求遵循者有特定属性
 - 总是声明为 var（即使是常量属性）
 - { get }：只读，可以用 let 或 var 实现
 - { get set }：可读写，必须用 var 实现
 
 ⚠️ 注意：
 - 协议不指定属性是存储属性还是计算属性
 - 只要求满足读写要求
 */
protocol FullyNamed {
    var fullName: String { get }
}

struct Person: FullyNamed {
    var fullName: String  // 存储属性
}

let john = Person(fullName: "John Appleseed")

class Starship: FullyNamed {
    var prefix: String?
    var name: String

    init(name: String, prefix: String? = nil) {
        self.name = name
        self.prefix = prefix
    }

    var fullName: String {  // 计算属性
        return (prefix != nil ? prefix! + " " : "") + name
    }
}

var ncc1701 = Starship(name: "Enterprise", prefix: "USS")
print(ncc1701.fullName)  // "USS Enterprise"

// ====================
// 方法要求 - Swift 1.0
// ====================
/*
 💡 核心概念：协议可以要求遵循者实现特定方法
 - 不支持默认参数值
 - 不提供方法体
 - 可以是实例方法或类型方法（static）
 */
protocol RandomNumberGenerator {
    func random() -> Double
}

class LinearCongruentialGenerator: RandomNumberGenerator {
    var lastRandom = 42.0
    let m = 139968.0
    let a = 3877.0
    let c = 29573.0

    func random() -> Double {
        lastRandom = ((lastRandom * a + c).truncatingRemainder(dividingBy: m))
        return lastRandom / m
    }
}

let generator = LinearCongruentialGenerator()
print("Random number: \(generator.random())")

// ====================
// Mutating 方法要求 - Swift 1.0
// ====================
/*
 💡 核心概念：mutating 允许方法修改值类型的 self
 - 协议中声明 mutating
 - 类实现时不需要 mutating（类方法总是可以修改 self）
 - 结构体和枚举实现时需要 mutating
 
 ⚠️ 注意：
 - mutating 关键字在协议定义中是必需的
 - 类遵循时可以省略 mutating（因为类方法默认可修改）
 */
protocol Togglable {
    mutating func toggle()
}

enum OnOffSwitch: Togglable {
    case off, on
    mutating func toggle() {
        switch self {
        case .off:
            self = .on
        case .on:
            self = .off
        }
    }
}

var lightSwitch = OnOffSwitch.off
lightSwitch.toggle()  // 现在是 .on

// ====================
// 构造器要求 - Swift 1.0
// ====================
/*
 💡 核心概念：协议可以要求遵循者实现特定构造器
 - 使用 init 声明
 - 类实现时需要 required 修饰符（确保子类也实现）
 - 可失败构造器使用 init?
 
 ⚠️ 注意：
 - required 确保子类也必须实现该构造器
 - 如果类是 final 的，可以省略 required
 */
protocol SomeInitProtocol {
    init(someParameter: Int)
}

class SomeClass: SomeInitProtocol {
    required init(someParameter: Int) {
        // required 确保子类也提供此构造器
    }
}

// ====================
// 协议作为类型 - Swift 1.0
// ====================
/*
 💡 核心概念：协议本身是一个类型
 - 可以作为变量、参数、返回值的类型
 - 可以存储任何遵循该协议的实例
 - 称为"存在类型"（Existential Type）
 
 ⚠️ 使用场景：
 - 函数参数类型（多态）
 - 集合元素类型（异构集合）
 - 属性类型（依赖注入）
 */
class Dice {
    let sides: Int
    let generator: RandomNumberGenerator  // 协议作为属性类型

    init(sides: Int, generator: RandomNumberGenerator) {  // 协议作为参数类型
        self.sides = sides
        self.generator = generator
    }

    func roll() -> Int {
        return Int(generator.random() * Double(sides)) + 1
    }
}

var d6 = Dice(sides: 6, generator: LinearCongruentialGenerator())
for _ in 1...5 {
    print("Random dice roll is \(d6.roll())")
}

// ====================
// 委托模式 (Delegation) - Swift 1.0
// ====================
/*
 💡 核心概念：委托模式是一种设计模式
 - 类或结构体将某些职责委托给另一个实例
 - 委托协议通常用 : AnyObject 约束（防止结构体遵循）
 - 使用 weak 避免循环引用
 
 ⚠️ 注意：
 - delegate 属性必须是 weak（避免循环引用）
 - : AnyObject 表示只能被类遵循
 - 协议方法通常是可选的（使用 @objc optional）
 */
protocol DiceGame {
    var dice: Dice { get }
    func play()
}

protocol DiceGameDelegate: AnyObject {  // AnyObject 约束：只能被类遵循
    func gameDidStart(_ game: DiceGame)
    func game(_ game: DiceGame, didStartNewTurnWithDiceRoll diceRoll: Int)
    func gameDidEnd(_ game: DiceGame)
}

class SnakesAndLadders: DiceGame {
    let finalSquare = 25
    let dice = Dice(sides: 6, generator: LinearCongruentialGenerator())
    var square = 0
    var board: [Int]
    // 很多实际场景中，代理对象内部会持有一个指向主体的指针以便反向操作
    // 设置 weak 弱引用避免循环引用
    weak var delegate: DiceGameDelegate?

    init() {
        board = Array(repeating: 0, count: finalSquare + 1)
        board[03] = +08; board[06] = +11; board[09] = +09; board[10] = +02
        board[14] = -10; board[19] = -11; board[22] = -02; board[24] = +08
    }

    func play() {
        square = 0
        delegate?.gameDidStart(self)  // 可选链调用
        gameLoop: while square != finalSquare {
            let diceRoll = dice.roll()
            delegate?.game(self, didStartNewTurnWithDiceRoll: diceRoll)
            switch square + diceRoll {
            case finalSquare:
                break gameLoop
            case let newSquare where newSquare > finalSquare:
                continue gameLoop
            default:
                square += diceRoll
                square += board[square]
            }
        }
        delegate?.gameDidEnd(self)
    }
}

class DiceGameTracker: DiceGameDelegate {
    var numberOfTurns = 0

    func gameDidStart(_ game: DiceGame) {
        numberOfTurns = 0
        if game is SnakesAndLadders {  // 类型检查
            print("Started a new game of Snakes and Ladders")
        }
    }

    func game(_ game: DiceGame, didStartNewTurnWithDiceRoll diceRoll: Int) {
        numberOfTurns += 1
        print("Rolled a \(diceRoll)")
    }

    func gameDidEnd(_ game: DiceGame) {
        print("The game lasted for \(numberOfTurns) turns")
    }
}

let tracker = DiceGameTracker()
let game = SnakesAndLadders()
game.delegate = tracker
game.play()

// ====================
// 协议扩展 - Swift 2.0
// ====================
/*
 💡 核心概念：协议扩展提供默认实现
 - 为协议方法提供默认实现
 - 遵循者可以覆盖默认实现
 - 可以添加新方法（不只是协议要求的）
 
 ⚠️ 注意：
 - 扩展不能添加存储属性
 - 类型方法使用 static
 */
extension RandomNumberGenerator {
    // 默认实现
    func randomBool() -> Bool {
        return random() > 0.5
    }
}

print("Random bool: \(generator.randomBool())")

// ====================
// 有条件地遵循协议 - Swift 4.1
// ====================
/*
 💡 核心概念：条件遵循（Conditional Conformance）
 - 当满足某些条件时，类型才遵循协议
 - 使用 where 子句指定条件
 
 📝 标准库示例：
 - Array<Element>: 当 Element 遵循 Equatable 时，Array 也遵循 Equatable
 - Optional<Wrapped>: 当 Wrapped 遵循 Equatable 时，Optional 也遵循 Equatable
 
 ⚠️ 注意：
 - 条件必须是编译时可确定的
 - 可以有多个条件（使用 where 子句）
 */

// 方式1：在类型声明时使用 where 子句
struct CustomArray<T>: Equatable where T: Equatable {
    var items: [T]

    static func == (lhs: CustomArray, rhs: CustomArray) -> Bool {
        return lhs.items == rhs.items
    }
}

// 方式2：通过扩展实现条件遵循（更常用的方式）
struct CustomStack<T> {
    var items: [T] = []
    
    mutating func push(_ item: T) {
        items.append(item)
    }
    
    mutating func pop() -> T? {
        return items.isEmpty ? nil : items.removeLast()
    }
}

// 只有当 T 遵循 Equatable 时，CustomStack 才遵循 Equatable
extension CustomStack: Equatable where T: Equatable {
    static func == (lhs: CustomStack, rhs: CustomStack) -> Bool {
        return lhs.items == rhs.items
    }
}

// 使用示例
let array1 = CustomArray(items: [1, 2, 3])
let array2 = CustomArray(items: [1, 2, 3])
print(array1 == array2)  // true

var stack1 = CustomStack(items: [1, 2, 3])
var stack2 = CustomStack(items: [1, 2, 3])
print(stack1 == stack2)  // true

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 协议定义属性和方法的蓝图                                   │
 │ ✅ 属性要求：{ get } 只读，{ get set } 可读写                 │
 │ ✅ mutating 方法：允许值类型修改 self                         │
 │ ✅ 协议可以作为类型使用（多态）                               │
 │ ✅ 委托模式：将职责委托给其他实例                             │
 │ ✅ 协议扩展：提供默认实现                                     │
 │ ✅ 条件遵循：满足条件时自动遵循协议                           │
 │                                                             │
 │ 🔍 常用标准协议：                                            │
 │   - Equatable：相等比较                                      │
 │   - Hashable：作为字典键或集合元素                            │
 │   - Comparable：大小比较                                     │
 │   - Codable：序列化/反序列化                                 │
 │   - CustomStringConvertible：自定义描述                      │
 └─────────────────────────────────────────────────────────────┘
 */
