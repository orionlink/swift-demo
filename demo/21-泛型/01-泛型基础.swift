// MARK: - 泛型基础
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 泛型 (Generics)                             │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 泛型允许编写灵活、可复用的代码                             │
 │ 2. 使用占位符类型 <T> 代替具体类型                            │
 │ 3. 支持类型约束、关联类型、where 子句                         │
 │                                                             │
 │ ⭐️ 核心概念：                                                │
 │ - 泛型函数：函数参数和返回值使用类型占位符                     │
 │ - 泛型类型：结构体、类、枚举使用类型占位符                     │
 │ - 类型约束：限制泛型参数必须满足的条件                        │
 │ - 关联类型：协议中的类型占位符                                │
 │                                                             │
 │ 📝 命名约定：                                                │
 │ - 单个类型：T, U, V                                          │
 │ - 有意义：Element, Key, Value                               │
 │ - 多个约束：使用描述性名称                                   │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 泛型函数 - Swift 1.0
// ====================
/*
 💡 核心概念：<T> 是类型占位符
 - 在函数名后声明 <T>
 - 函数体内 T 可以作为类型使用
 - 调用时编译器自动推断 T 的具体类型
 
 ⚠️ 注意：
 - T 可以是任何类型
 - 多个参数使用相同 T，必须是相同类型
 - 使用 inout 允许修改参数
 */
func swapTwoValues<T>(_ a: inout T, _ b: inout T) {
    let temporaryA = a
    a = b
    b = temporaryA
}

var someInt = 3
var anotherInt = 107
swapTwoValues(&someInt, &anotherInt)
print("someInt: \(someInt), anotherInt: \(anotherInt)")

var someString = "hello"
var anotherString = "world"
swapTwoValues(&someString, &anotherString)
print("someString: \(someString), anotherString: \(anotherString)")

// ====================
// 泛型类型 - Swift 1.0
// ====================
/*
 💡 核心概念：泛型类型在类型定义中使用类型占位符
 - 结构体、类、枚举都可以是泛型
 - 类型名后声明 <Element>
 - 实例化时指定具体类型
 
 ⚠️ 注意：
 - 泛型类型可以有多个类型参数 <K, V>
 - 标准库大量使用泛型：Array<Element>, Dictionary<Key, Value>
 */
struct Stack<Element> {
    var items: [Element] = []

    mutating func push(_ item: Element) {
        items.append(item)
    }

    mutating func pop() -> Element {
        return items.removeLast()
    }
}

var intStack = Stack<Int>()
intStack.push(1)
intStack.push(2)
print(intStack.pop())  // 2

var stringStack = Stack<String>()
stringStack.push("hello")
stringStack.push("world")
print(stringStack.pop())  // "world"

// ====================
// 扩展泛型类型 - Swift 1.0
// ====================
/*
 💡 核心概念：扩展泛型类型时，类型参数自动可用
 - 不需要在扩展中重复声明 <Element>
 - 可以添加新的属性和方法
 - 可以添加条件扩展（where 子句）
 */
extension Stack {
    var topItem: Element? {
        return items.isEmpty ? nil : items[items.count - 1]
    }
}

if let topItem = intStack.topItem {
    print("Top item: \(topItem)")
}

// ====================
// 类型约束 - Swift 1.0
// ====================
/*
 💡 核心概念：限制泛型参数必须满足的条件
 - <T: SomeProtocol>：T 必须遵循 SomeProtocol
 - <T: SomeClass>：T 必须继承 SomeClass
 - <T: Protocol1 & Protocol2>：T 必须同时遵循多个协议
 
 ⚠️ 常用约束：
 - Equatable：可以比较相等
 - Hashable：可以作为字典键
 - Comparable：可以比较大小
 - Numeric：数值类型
 */
func findIndex<T: Equatable>(of valueToFind: T, in array: [T]) -> Int? {
    for (index, value) in array.enumerated() {
        if value == valueToFind {  // 需要 Equatable 约束才能使用 ==
            return index
        }
    }
    return nil
}

let strings = ["cat", "dog", "llama", "parakeet", "terrapin"]
if let index = findIndex(of: "llama", in: strings) {
    print("Found at index: \(index)")  // 2
}

// ====================
// 关联类型 (Associated Type) - Swift 1.0
// ====================
/*
 💡 核心概念：协议中的类型占位符
 - 使用 associatedtype 声明
 - 遵循协议时指定具体类型
 - 编译器可以自动推断类型
 
 ⚠️ 注意：
 - 协议本身不能是泛型（不能 protocol Container<T>）
 - 使用关联类型代替泛型参数
 - 可以添加约束：associatedtype Item: Equatable
 */
protocol Container {
    associatedtype Item  // 关联类型
    mutating func append(_ item: Item)
    var count: Int { get }
    subscript(i: Int) -> Item { get }
}

struct IntStack2: Container {
    var items: [Int] = []

    // Item 类型自动推断为 Int
    mutating func append(_ item: Int) {
        items.append(item)
    }

    var count: Int {
        return items.count
    }

    subscript(i: Int) -> Int {
        return items[i]
    }
}

// ====================
// where 子句 - Swift 1.0
// ====================
/*
 💡 核心概念：where 子句添加额外约束
 - 可以约束关联类型
 - 可以约束类型参数
 - 可以约束继承关系
 
 ⚠️ 使用场景：
 - 扩展中添加条件方法
 - 函数中添加类型约束
 - 关联类型约束
 */
extension Container where Item: Equatable {
    // 只有 Item 遵循 Equatable 时才有此方法
    func startsWith(_ item: Item) -> Bool {
        return count >= 1 && self[0] == item
    }
}

extension Container where Item == Double {
    // 只有 Item 是 Double 时才有此属性
    var average: Double {
        var sum = 0.0
        for i in 0..<count {
            sum += self[i]
        }
        return sum / Double(count)
    }
}

// ====================
// 泛型下标 - Swift 4.0
// ====================
/*
 💡 核心概念：下标也可以是泛型的
 - subscript 后声明类型参数
 - 可以添加 where 约束
 */
extension Container {
    subscript<Indices: Sequence>(indices: Indices) -> [Item]
        where Indices.Iterator.Element == Int {
        var result: [Item] = []
        for index in indices {
            result.append(self[index])
        }
        return result
    }
}

// ====================
// 泛型类 - Swift 1.0
// ====================
/*
 💡 核心概念：类也可以是泛型
 - 继承泛型类时需要指定具体类型
 - 或保持泛型继续传递
 
 ⚠️ 注意：
 - 泛型类不能继承非泛型类时丢失泛型信息
 - 子类需要指定或保留泛型参数
 */
class GenericClass<T> {
    var value: T

    init(value: T) {
        self.value = value
    }

    func getValue() -> T {
        return value
    }
}

let genericInt = GenericClass(value: 42)
print(genericInt.getValue())

// ====================
// 多类型参数 - Swift 1.0
// ====================
/*
 💡 核心概念：泛型可以有多个类型参数
 - 使用逗号分隔：<K, V>
 - 每个参数可以有独立的约束
 
 📝 标准库示例：
 - Dictionary<Key, Value> where Key: Hashable
 */
func makeDictionary<K, V>(from pairs: [(K, V)]) -> [K: V] where K: Hashable {
    var dict = [K: V]()
    for (key, value) in pairs {
        dict[key] = value
    }
    return dict
}

let pairs = [("a", 1), ("b", 2), ("c", 3)]
let dict = makeDictionary(from: pairs)
print(dict)  // ["a": 1, "b": 2, "c": 3]

// ====================
// 泛型协议（关联类型）- Swift 1.0
// ====================
/*
 💡 核心概念：协议使用关联类型实现泛型
 - 协议不能直接使用泛型参数
 - 使用 associatedtype 声明关联类型
 - 遵循协议时指定具体类型
 */
protocol Transformable {
    associatedtype Input
    associatedtype Output

    func transform(_ input: Input) -> Output
}

struct IntToStringTransformer: Transformable {
    typealias Input = Int
    typealias Output = String

    func transform(_ input: Int) -> String {
        return "Number: \(input)"
    }
}

// ====================
// 泛型约束组合 - Swift 1.0
// ====================
/*
 💡 核心概念：组合多个约束
 - 使用 & 组合多个协议要求
 - 使用 where 子句添加更复杂的约束
 
 📝 常见组合：
 - <T: Comparable & Equatable>：同时遵循多个协议
 - <T: Sequence> where T.Element: Equatable：约束关联类型
 */
// 示例：处理可比较的集合
func findMax<T: Sequence>(_ sequence: T) -> T.Element? where T.Element: Comparable {
    var iterator = sequence.makeIterator()
    guard var max = iterator.next() else {
        return nil
    }
    while let element = iterator.next() {
        if element > max {
            max = element
        }
    }
    return max
}

let numbers = [3, 1, 4, 1, 5, 9, 2, 6]
if let max = findMax(numbers) {
    print("最大值: \(max)")  // 9
}

// ====================
// 不透明类型 some - Swift 5.1
// ====================
/*
 💡 核心概念：some 关键字隐藏具体类型
 - 返回值类型：隐藏具体类型，只暴露协议
 - 编译器知道具体类型（不同于 any）
 - 必须返回同一具体类型
 
 🔍 some vs any：
 ┌──────────────┬────────────────────────┬────────────────────────┐
 │     特性     │         some           │          any           │
 ├──────────────┼────────────────────────┼────────────────────────┤
 │  类型信息    │  编译器知道具体类型     │  运行时类型擦除         │
 │  性能        │  更好（静态分发）       │  较差（动态分发）       │
 │  灵活性      │  必须返回同一类型       │  可以返回不同类型       │
 │  使用场景    │  SwiftUI View          │  异构集合              │
 └──────────────┴────────────────────────┴────────────────────────┘
 */
protocol Shape {
    func draw() -> String
}

struct Circle2: Shape {
    var radius: Double
    func draw() -> String {
        return "Circle with radius \(radius)"
    }
}

struct Square: Shape {
    var side: Double
    func draw() -> String {
        return "Square with side \(side)"
    }
}

// 返回不透明类型（隐藏具体类型，但编译器知道）
func makeCircle(radius: Double) -> some Shape {
    return Circle2(radius: radius)
}

let shape = makeCircle(radius: 5.0)
print(shape.draw())

// ====================
// some 参数 - Swift 5.7
// ====================
/*
 💡 核心概念：some 作为参数类型
 - 简化泛型函数语法
 - 不需要显式声明泛型参数
 */
func drawShape(_ shape: some Shape) {
    print(shape.draw())
}

drawShape(Circle2(radius: 3.0))

// ====================
// any 类型 - Swift 5.6
// ====================
/*
 💡 核心概念：any 是存在类型（Existential Type）
 - 存储任何遵循协议的值
 - 运行时类型擦除
 - 用于异构集合
 
 ⚠️ 注意：
 - any 有运行时开销
 - 优先使用 some 或泛型
 - 只在需要类型擦除时使用 any
 */
let shapes2: [any Shape] = [
    Circle2(radius: 1.0),
    Square(side: 2.0)  // 可以是不同的具体类型
]

for s in shapes2 {
    print(s.draw())
}

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ <T> 声明类型占位符，实现代码复用                            │
 │ ✅ 泛型函数、泛型类型（struct/class/enum）                    │
 │ ✅ 类型约束 <T: Protocol> 限制泛型参数                        │
 │ ✅ 关联类型 associatedtype 用于协议                          │
 │ ✅ where 子句添加额外约束                                    │
 │ ✅ some 返回不透明类型，编译器知道具体类型                     │
 │ ✅ any 存在类型，运行时类型擦除                               │
 │                                                             │
 │ 🔍 最佳实践：                                                │
 │   - 优先使用泛型和 some                                      │
 │   - 需要异构集合时使用 any                                   │
 │   - 使用有意义的类型参数名                                   │
 │   - 合理使用约束提高类型安全                                 │
 └─────────────────────────────────────────────────────────────┘
 */
