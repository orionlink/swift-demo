// MARK: - 协议高级特性
// Swift 协议的高级用法

// ====================
// 关联类型 - Swift 1.0
// ====================
protocol Container {
    associatedtype Item
    mutating func append(_ item: Item)
    var count: Int { get }
    subscript(i: Int) -> Item { get }
}

struct IntStack: Container {
    var items: [Int] = []

    mutating func push(_ item: Int) {
        items.append(item)
    }

    mutating func pop() -> Int {
        return items.removeLast()
    }

    // 关联类型推断为 Int
    mutating func append(_ item: Int) {
        self.push(item)
    }

    var count: Int {
        return items.count
    }

    subscript(i: Int) -> Int {
        return items[i]
    }
}

// 泛型容器
struct Stack<Element>: Container {
    var items: [Element] = []

    mutating func push(_ item: Element) {
        items.append(item)
    }

    mutating func pop() -> Element {
        return items.removeLast()
    }

    mutating func append(_ item: Element) {
        self.push(item)
    }

    var count: Int {
        return items.count
    }

    subscript(i: Int) -> Element {
        return items[i]
    }
}

// ====================
// 关联类型约束 - Swift 1.0
// ====================
protocol SuffixableContainer: Container {
    associatedtype Suffix: SuffixableContainer where Suffix.Item == Item
    func suffix(_ size: Int) -> Suffix
}

extension Stack: SuffixableContainer {
    func suffix(_ size: Int) -> Stack {
        var result = Stack()
        for index in (count-size)..<count {
            result.append(self[index])
        }
        return result
    }
}

// ====================
// 协议继承 - Swift 1.0
// ====================
protocol TextRepresentable {
    var textualDescription: String { get }
}

protocol PrettyTextRepresentable: TextRepresentable {
    var prettyTextualDescription: String { get }
}

struct Hamster: PrettyTextRepresentable {
    var name: String
    var textualDescription: String { return "A hamster named \(name)" }
    var prettyTextualDescription: String { return "🐹 \(name)" }
}

// ====================
// 类专属协议 - Swift 1.0
// ====================
// AnyObject 限制协议只能被类遵循
protocol ClassOnlyProtocol: AnyObject {
    func classOnlyMethod()
}

class MyClass: ClassOnlyProtocol {
    func classOnlyMethod() {
        print("Class only method")
    }
}

// ====================
// 协议组合 - Swift 1.0
// ====================
protocol Named {
    var name: String { get }
}

protocol Aged {
    var age: Int { get }
}

struct Person2: Named, Aged {
    var name: String
    var age: Int
}

func wishHappyBirthday(to celebrator: Named & Aged) {
    print("Happy birthday, \(celebrator.name), you're \(celebrator.age)!")
}

let birthdayPerson = Person2(name: "Malcolm", age: 21)
wishHappyBirthday(to: birthdayPerson)

// ====================
// 协议检查与转换 - Swift 1.0
// ====================
let objects: [Any] = [
    Circle(radius: 2.0),
    Country(area: 243_610),
    Animal(legs: 4)
]

for object in objects {
    if let object = object as? HasArea {
        print("Area is \(object.area)")
    }
}

// 提前定义
protocol HasArea {
    var area: Double { get }
}

class Circle: HasArea {
    let radius: Double
    var area: Double { return radius * radius * Double.pi }
    init(radius: Double) { self.radius = radius }
}

class Country: HasArea {
    let area: Double
    init(area: Double) { self.area = area }
}

class Animal {
    let legs: Int
    init(legs: Int) { self.legs = legs }
}

// ====================
// 可选协议要求 - Swift 1.0
// ====================
// 使用 @objc 标记的协议可以有可选要求
import Foundation

@objc protocol CounterDataSource {
    @objc optional func increment(forCount count: Int) -> Int
    @objc optional var fixedIncrement: Int { get }
}

class TowardsZeroSource: CounterDataSource {
    func increment(forCount count: Int) -> Int {
        if count == 0 {
            return 0
        } else if count < 0 {
            return 1
        } else {
            return -1
        }
    }
}

// ====================
// 协议扩展提供默认实现 - Swift 2.0
// ====================
protocol TextRepresentable2 {
    var textDescription: String { get }
}

extension TextRepresentable2 {
    var textDescription: String {
        return "Default description"
    }
}

struct MyType: TextRepresentable2 {
    // 不实现 textDescription，使用默认值
}

// ====================
// 为协议扩展添加约束 - Swift 2.0
// ====================
extension Container where Item: Equatable {
    func startsWith(_ item: Item) -> Bool {
        return count >= 1 && self[0] == item
    }
}

extension Container where Item == Double {
    func average() -> Double {
        var sum = 0.0
        for index in 0..<count {
            sum += self[index]
        }
        return sum / Double(count)
    }
}

var doubleStack = Stack<Double>()
doubleStack.append(1.0)
doubleStack.append(2.0)
doubleStack.append(3.0)
print("Average: \(doubleStack.average())")  // 2.0

// ====================
// Opaque Types (some) - Swift 5.1
// ====================
protocol Shape {
    func draw() -> String
}

struct Triangle: Shape {
    var size: Int
    func draw() -> String {
        var result: [String] = []
        for length in 1...size {
            result.append(String(repeating: "*", count: length))
        }
        return result.joined(separator: "\n")
    }
}

// 返回不透明类型
func makeTriangle(size: Int) -> some Shape {
    return Triangle(size: size)
}

let triangle = makeTriangle(size: 3)
print(triangle.draw())

// ====================
// Existential (any) - Swift 5.6
// ====================
// any 关键字显式声明存在类型
let shapes: [any Shape] = [
    Triangle(size: 3),
    FlippedShape(shape: Triangle(size: 3)),
    JoinedShape(top: Triangle(size: 2), bottom: Triangle(size: 2))
]

for shape in shapes {
    print(type(of: shape))
}

// 提前定义
struct FlippedShape: Shape {
    var shape: any Shape
    func draw() -> String {
        return shape.draw()
    }
}

struct JoinedShape: Shape {
    var top: any Shape
    var bottom: any Shape
    func draw() -> String {
        return top.draw() + "\n" + bottom.draw()
    }
}

// ====================
// Primary Associated Types - Swift 5.7
// ====================
// 协议可以使用尖括号声明主要关联类型
protocol Container2<Item> {
    associatedtype Item
    var count: Int { get }
    subscript(i: Int) -> Item { get }
}

// 使用时可以指定关联类型
func processContainer(_ container: some Container2<Int>) {
    for i in 0..<container.count {
        print(container[i])
    }
}
