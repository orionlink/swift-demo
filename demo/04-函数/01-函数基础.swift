// MARK: - 函数基础
// Swift 函数定义与调用

// ====================
// 定义和调用函数 - Swift 1.0
// ====================
func greet(person: String) -> String {
    let greeting = "Hello, " + person + "!"
    return greeting
}

print(greet(person: "Anna"))
print(greet(person: "Brian"))

// 简化函数体
func greetAgain(person: String) -> String {
    return "Hello again, " + person + "!"
}

// 更简化的写法 - 单表达式函数隐式返回 - Swift 5.1
func greetOneLiner(person: String) -> String {
    "Hello, " + person + "!"  // 省略 return
}

// ====================
// 函数参数和返回值 - Swift 1.0
// ====================

// 无参数函数
func sayHelloWorld() -> String {
    return "hello, world"
}
print(sayHelloWorld())

// 多参数函数
func greet(person: String, alreadyGreeted: Bool) -> String {
    if alreadyGreeted {
        return greetAgain(person: person)
    } else {
        return greet(person: person)
    }
}
print(greet(person: "Tim", alreadyGreeted: true))

// 无返回值函数
func greetWithoutReturn(person: String) {
    print("Hello, \(person)!")
}
greetWithoutReturn(person: "Dave")

// 严格来说，无返回值函数返回 Void（空元组）

// 忽略返回值
func printAndCount(string: String) -> Int {
    print(string)
    return string.count
}
func printWithoutCounting(string: String) {
    let _ = printAndCount(string: string)  // 忽略返回值
}
printWithoutCounting(string: "hello, world")

// 多返回值函数（使用元组）
func minMax(array: [Int]) -> (min: Int, max: Int) {
    var currentMin = array[0]
    var currentMax = array[0]
    for value in array[1..<array.count] {
        if value < currentMin {
            currentMin = value
        } else if value > currentMax {
            currentMax = value
        }
    }
    return (currentMin, currentMax)
}

let bounds = minMax(array: [8, -6, 2, 109, 3, 71])
print("min is \(bounds.min) and max is \(bounds.max)")

// 可选元组返回类型
func minMaxOptional(array: [Int]) -> (min: Int, max: Int)? {
    if array.isEmpty { return nil }
    var currentMin = array[0]
    var currentMax = array[0]
    for value in array[1..<array.count] {
        if value < currentMin {
            currentMin = value
        } else if value > currentMax {
            currentMax = value
        }
    }
    return (currentMin, currentMax)
}

if let bounds2 = minMaxOptional(array: [8, -6, 2, 109, 3, 71]) {
    print("min is \(bounds2.min) and max is \(bounds2.max)")
}

// 隐式返回可选元组
func minMaxImplicit(array: [Int]) -> (min: Int, max: Int)? {
    guard !array.isEmpty else { return nil }

    var currentMin = array[0]
    var currentMax = array[0]

    for value in array[1..<array.count] {
        if value < currentMin {
            currentMin = value
        } else if value > currentMax {
            currentMax = value
        }
    }

    // 单表达式隐式返回 - Swift 5.1
    return (currentMin, currentMax)
}

// ====================
// 函数参数标签和参数名 - Swift 1.0
// ====================

// 默认情况下，函数参数使用参数名称来作为它们的参数标签。
// 每个参数有参数标签（调用时使用）和参数名（函数体内使用）
func someFunction(firstParameterName: Int, secondParameterName: Int) {
    // firstParameterName 和 secondParameterName 指代第一个和第二个参数值
}
someFunction(firstParameterName: 1, secondParameterName: 2)
// someFunction(1, 2) // 报错，没有忽略函数标签

// 指定参数标签
func greet2(person: String, from hometown: String) -> String {
    return "Hello \(person)! Glad you could visit from \(hometown)."
}
print(greet2(person: "Bill", from: "Cupertino"))

// 省略参数标签（使用 _）
func someFunction2(_ firstParameterName: Int, secondParameterName: Int) {
    // ...
}
someFunction2(1, secondParameterName: 2)

// 默认参数值
func someFunction3(parameterWithDefault: Int = 12) {
    // 如果不传参，parameterWithDefault 默认为 12
}
someFunction3(parameterWithDefault: 6)  // 显式传参
someFunction3()  // 使用默认值

// 可变参数 - Swift 1.0
func arithmeticMean(_ numbers: Double...) -> Double {
    var total: Double = 0
    for number in numbers {
        total += number
    }
    return total / Double(numbers.count)
}
arithmeticMean(1, 2, 3, 4, 5)      // 返回 3.0
arithmeticMean(3, 8.25, 18.75)     // 返回 10.0

// 可变参数后的参数必须有标签
func moreParameters(_ numbers: Double..., name: String) -> Double {
    print("Calculating for \(name)")
    var total: Double = 0
    for number in numbers {
        total += number
    }
    return total / Double(numbers.count)
}
print(moreParameters(1, 2, 3, name: "test"))  // 2.0

// ====================
// 输入输出参数 - Swift 1.0
// ====================
// inout 关键字让函数可以修改参数值
func swapTwoInts(_ a: inout Int, _ b: inout Int) {
    let temporaryA = a
    a = b
    b = temporaryA
}

var someInt = 3
var anotherInt = 107
swapTwoInts(&someInt, &anotherInt)
print("someInt is now \(someInt), and anotherInt is now \(anotherInt)")
// "someInt is now 107, and anotherInt is now 3"

// 注意：inout 参数不能有默认值，可变参数不能标记为 inout

// ====================
// 函数重载 - Swift 1.0
// ====================
// 可以定义同名但参数不同的函数
func process(_ value: Int) {
    print("Processing int: \(value)")
}

func process(_ value: String) {
    print("Processing string: \(value)")
}

func process(_ value: Double) {
    print("Processing double: \(value)")
}

process(42)       // Processing int: 42
process("hello")  // Processing string: hello
process(3.14)     // Processing double: 3.14
