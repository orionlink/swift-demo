// MARK: - 函数类型与嵌套函数
// Swift 函数是一等公民

// ====================
// 函数类型 - Swift 1.0
// ====================
// 每个函数都有特定的函数类型
// (参数类型) -> 返回类型

func addTwoInts(_ a: Int, _ b: Int) -> Int {
    return a + b
}
// 类型: (Int, Int) -> Int

func multiplyTwoInts(_ a: Int, _ b: Int) -> Int {
    return a * b
}
// 类型: (Int, Int) -> Int

func printHelloWorld() {
    print("hello, world")
}
// 类型: () -> Void

// ====================
// 使用函数类型 - Swift 1.0
// ====================
// 将函数赋值给变量
var mathFunction: (Int, Int) -> Int = addTwoInts
print("Result: \(mathFunction(2, 3))")  // "Result: 5"

// 类型推断
let anotherMathFunction = addTwoInts  // 自动推断为 (Int, Int) -> Int

// 可以将不同类型的函数赋给同一个变量
mathFunction = multiplyTwoInts
print("Result: \(mathFunction(2, 3))")  // "Result: 6"

// ====================
// 函数类型作为参数 - Swift 1.0
// ====================
func printMathResult(_ mathFunction: (Int, Int) -> Int, _ a: Int, _ b: Int) {
    print("Result: \(mathFunction(a, b))")
}
printMathResult(addTwoInts, 3, 5)  // "Result: 8"

// ====================
// 函数类型作为返回值 - Swift 1.0
// ====================
func stepForward(_ input: Int) -> Int {
    return input + 1
}

func stepBackward(_ input: Int) -> Int {
    return input - 1
}

func chooseStepFunction(backward: Bool) -> (Int) -> Int {
    return backward ? stepBackward : stepForward
}

var currentValue = 3
let moveNearerToZero = chooseStepFunction(backward: currentValue > 0)
// moveNearerToZero 现在指向 stepBackward() 函数

print("Counting to zero:")
while currentValue != 0 {
    print("\(currentValue)... ")
    currentValue = moveNearerToZero(currentValue)
}
print("zero!")

// ====================
// 嵌套函数 - Swift 1.0
// ====================
// 函数可以定义在其他函数内部
func chooseStepFunction2(backward: Bool) -> (Int) -> Int {
    func stepForward(input: Int) -> Int { return input + 1 }
    func stepBackward(input: Int) -> Int { return input - 1 }
    return backward ? stepBackward : stepForward
}

var currentValue2 = -4
let moveNearerToZero2 = chooseStepFunction2(backward: currentValue2 > 0)
// moveNearerToZero2 现在指向嵌套的 stepForward() 函数
while currentValue2 != 0 {
    print("\(currentValue2)... ")
    currentValue2 = moveNearerToZero2(currentValue2)
}
print("zero!")

// ====================
// 闭包作为返回值 - Swift 1.0
// ====================
// 函数可以返回闭包
func makeIncrementer(forIncrement amount: Int) -> () -> Int {
    var runningTotal = 0
    func incrementer() -> Int {
        runningTotal += amount
        return runningTotal
    }
    return incrementer
}

let incrementByTen = makeIncrementer(forIncrement: 10)
incrementByTen()  // 返回 10
incrementByTen()  // 返回 20
incrementByTen()  // 返回 30

let incrementBySeven = makeIncrementer(forIncrement: 7)
incrementBySeven()  // 返回 7
incrementByTen()    // 返回 40（独立的引用）

// ====================
// 函数作为值捕获 - Swift 1.0
// ====================
// 函数和闭包可以捕获周围上下文中的变量
func makeCounter() -> () -> Int {
    var count = 0
    return {
        count += 1
        return count
    }
}

let counter = makeCounter()
print(counter())  // 1
print(counter())  // 2
print(counter())  // 3

// ====================
// 函数类型的可选 - Swift 1.0
// ====================
var optionalMathFunction: ((Int, Int) -> Int)? = addTwoInts
if let function = optionalMathFunction {
    print(function(2, 3))  // 5
}

optionalMathFunction = nil

// ====================
// 函数类型别名 - Swift 1.0
// ====================
typealias IntOperation = (Int, Int) -> Int

func performOperation(_ a: Int, _ b: Int, using operation: IntOperation) -> Int {
    return operation(a, b)
}

let result = performOperation(5, 3, using: addTwoInts)
print(result)  // 8

// ====================
// 高阶函数示例 - Swift 1.0
// ====================
// 函数接受函数作为参数或返回函数
func applyTwice(_ value: Int, _ transform: (Int) -> Int) -> Int {
    return transform(transform(value))
}

func double(_ x: Int) -> Int { return x * 2 }

print(applyTwice(3, double))  // 12 (3 * 2 * 2)

// 函数组合
func compose<A, B, C>(_ f: @escaping (B) -> C, _ g: @escaping (A) -> B) -> (A) -> C {
    return { x in f(g(x)) }
}

func addOne(_ x: Int) -> Int { return x + 1 }
func double2(_ x: Int) -> Int { return x * 2 }

let addOneThenDouble = compose(double2, addOne)
print(addOneThenDouble(3))  // 8 ((3 + 1) * 2)
