// MARK: - 闭包表达式
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 闭包                                        │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 闭包是自包含的功能代码块，类似于匿名函数                    │
 │ 2. 闭包可以捕获和存储其所在上下文中的常量和变量                │
 │ 3. Swift 闭包有三种形式：                                    │
 │    - 全局函数：有名字，不捕获任何值                           │
 │    - 嵌套函数：有名字，可以捕获外层函数的值                    │
 │    - 闭包表达式：无名字，可以捕获上下文的值                    │
 │                                                             │
 │ ⭐️ 闭包特点：                                                │
 │ - 推断参数和返回值类型                                       │
 │ - 单表达式隐式返回                                           │
 │ - 简写参数名 ($0, $1, ...)                                   │
 │ - 尾随闭包语法                                               │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 闭包表达式语法 - Swift 1.0
// ====================
/*
 💡 核心概念：闭包表达式语法
 { (parameters) -> return type in
     statements
 }
 
 - parameters：参数列表，可以使用 inout、variadic 等
 - return type：返回值类型
 - in：关键字，分隔声明和实现
 
 ⚠️ 注意：
 - 闭包是引用类型（赋值时共享同一实例）
 - 闭包参数不能有默认值
 */
let names = ["Chris", "Alex", "Ewa", "Barry", "Daniella"]

// 使用函数作为参数
func backward(_ s1: String, _ s2: String) -> Bool {
    return s1 > s2
}
var reversedNames = names.sorted(by: backward)

// 使用完整闭包表达式
reversedNames = names.sorted(by: { (s1: String, s2: String) -> Bool in
    return s1 > s2
})

// 单行写法
reversedNames = names.sorted(by: { (s1: String, s2: String) -> Bool in return s1 > s2 })

// ====================
// 根据上下文推断类型 - Swift 1.0
// ====================
/*
 💡 核心概念：类型推断
 - 编译器可以根据上下文推断闭包参数和返回值类型
 - sorted(by:) 方法已知需要 (String, String) -> Bool 类型
 - 省略类型可以让代码更简洁
 
 ⚠️ 最佳实践：
 - 简单闭包可以省略类型
 - 复杂闭包建议保留类型以提高可读性
 */
reversedNames = names.sorted(by: { s1, s2 in return s1 > s2 })

// ====================
// 单表达式闭包隐式返回 - Swift 1.0
// ====================
/*
 💡 核心概念：单表达式隐式返回
 - 如果闭包体只有一个表达式，可以省略 return
 - 使代码更加简洁
 
 ⚠️ 注意：只有单表达式闭包才能省略 return
 */
reversedNames = names.sorted(by: { s1, s2 in s1 > s2 })

// ====================
// 简写参数名 - Swift 1.0
// ====================
/*
 💡 核心概念：简写参数名 $0, $1, $2...
 - $0 表示第一个参数
 - $1 表示第二个参数
 - 以此类推...
 
 ⚠️ 使用建议：
 - 参数含义明确时可以使用（如数值比较）
 - 参数含义不明确时，建议使用命名参数
 - 避免过度使用，影响可读性
 */
reversedNames = names.sorted(by: { $0 > $1 })

// ====================
// 运算符方法 - Swift 1.0
// ====================
/*
 💡 核心概念：运算符方法
 - Swift 的运算符本质上是函数
 - String 的 > 方法签名刚好是 (String, String) -> Bool
 - 可以直接传递运算符作为闭包
 
 🔍 原理：String 类型实现了 > 运算符
 static func > (lhs: String, rhs: String) -> Bool
 */
reversedNames = names.sorted(by: >)

// ====================
// 尾随闭包 - Swift 1.0
// ====================
/*
 💡 核心概念：尾随闭包语法
 - 当闭包是函数的最后一个参数时，可以写在括号外面
 - 语法：function() { closure } 或 function { closure }
 - 闭包体较长时特别有用，提高可读性
 
 ⚠️ 使用场景：
 - 闭包体较长时
 - 多个闭包参数时（最后一个可用尾随闭包）
 - 常见于高阶函数：map, filter, reduce, forEach 等
 */
reversedNames = names.sorted { $0 > $1 }

// 闭包体较长时的尾随闭包示例
let digitNames = [
    0: "Zero", 1: "One", 2: "Two",   3: "Three", 4: "Four",
    5: "Five", 6: "Six", 7: "Seven", 8: "Eight", 9: "Nine"
]
let numbers = [16, 58, 510]

let strings = numbers.map { (number) -> String in
    var number = number
    var output = ""
    repeat {
        output = digitNames[number % 10]! + output
        number /= 10
    } while number > 0
    return output
}
// strings = ["OneSix", "FiveEight", "FiveOneZero"]

// ====================
// 捕获值 - Swift 1.0
// ====================
/*
 💡 核心概念：闭包可以捕获周围的常量和变量
 - 捕获的值在闭包内仍然可用和修改
 - 即使定义这些值的作用域已不存在，闭包仍可访问
 - 闭包是引用类型，共享捕获的值
 
 ⚠️ 内存管理：
 - 闭包捕获变量是强引用（可能导致循环引用）
 - 使用 [weak self] 或 [unowned self] 避免循环引用
 - 捕获列表 [value] 可以控制捕获方式
 */
func makeIncrementer(forIncrement amount: Int) -> () -> Int {
    var runningTotal = 0
    func incrementer() -> Int {
        runningTotal += amount  // 捕获了 runningTotal 和 amount
        return runningTotal
    }
    return incrementer
}

let incrementByTen = makeIncrementer(forIncrement: 10)
incrementByTen()  // 10
incrementByTen()  // 20
incrementByTen()  // 30

let incrementBySeven = makeIncrementer(forIncrement: 7)
incrementBySeven()  // 7（新的闭包实例，独立的 runningTotal）

// ====================
// 闭包是引用类型 - Swift 1.0
// ====================
/*
 💡 核心概念：闭包是引用类型
 - 赋值给变量/常量时，不会创建新的闭包副本
 - 多个变量/常量可以引用同一个闭包
 - 修改闭包捕获的值会影响所有引用
 
 ⚠️ 注意：
 - 与值类型（struct, enum）不同
 - 类似于类的行为
 */
let incrementByTen2 = incrementByTen
incrementByTen2()  // 40（与 incrementByTen 共享状态）

// ====================
// 逃逸闭包 (@escaping) - Swift 3.0
// ====================
/*
 💡 核心概念：逃逸闭包
 - 闭包作为参数传递给函数，但在函数返回后才被调用
 - 使用 @escaping 标记
 - 常见场景：异步操作、存储闭包供后续使用
 
 ⚠️ 逃逸闭包的规则：
 1. 必须显式引用 self（提醒开发者注意循环引用）
 2. @escaping 闭包不能捕获可变的结构体/枚举属性
 
 🔍 非逃逸闭包 vs 逃逸闭包：
 - 非逃逸：闭包在函数返回前执行完毕，编译器有更多优化
 - 逃逸：闭包可能在函数返回后执行，需要注意生命周期
 */
var completionHandlers: [() -> Void] = []

func someFunctionWithEscapingClosure(completionHandler: @escaping () -> Void) {
    completionHandlers.append(completionHandler)  // 闭包被存储，逃逸了
}

func someFunctionWithNonescapingClosure(closure: () -> Void) {
    closure()  // 闭包立即执行，没有逃逸
}

class SomeClass {
    var x = 10
    func doSomething() {
        // 逃逸闭包必须显式引用 self
        someFunctionWithEscapingClosure { self.x = 100 }
        // 非逃逸闭包可以隐式引用 self
        someFunctionWithNonescapingClosure { x = 200 }
    }
}

let instance = SomeClass()
instance.doSomething()
print(instance.x)  // 200（非逃逸闭包立即执行）

completionHandlers.first?()
print(instance.x)  // 100（逃逸闭包稍后执行）

// ====================
// 自动闭包 (@autoclosure) - Swift 1.0
// ====================
/*
 💡 核心概念：自动闭包
 - 自动将表达式包装成闭包
 - 延迟求值（只有在调用时才执行表达式）
 - 不需要手动写花括号
 
 ⚠️ 使用场景：
 - 断言函数：assert(condition, message)
 - 日志函数：延迟计算日志信息
 - 短路逻辑：&&, || 运算符
 
 ⚠️ 注意事项：
 - 过度使用会降低代码可读性
 - 调用者可能不知道表达式被延迟执行
 */
var customersInLine = ["Chris", "Alex", "Ewa", "Barry", "Daniella"]
print(customersInLine.count)  // 5

// 手动创建闭包（不立即执行）
let customerProvider = { customersInLine.remove(at: 0) }  // 不会立即执行
print(customersInLine.count)  // 5（仍然是 5，因为闭包未执行）

print("Now serving \(customerProvider())!")  // "Now serving Chris!"
print(customersInLine.count)  // 4（闭包执行后数组变了）

// 使用 @autoclosure 自动包装
func serve(customer customerProvider: @autoclosure () -> String) {
    print("Now serving \(customerProvider())!")
}
serve(customer: customersInLine.remove(at: 0))  // 自动包装成闭包

// @autoclosure + @escaping 组合
/*
 💡 核心概念：组合使用
 - @autoclosure + @escaping：自动包装 + 允许逃逸
 - 用于需要延迟执行且存储闭包的场景
 
 ⚠️ 内存注意：
 - 逃逸闭包持有引用，可能导致循环引用
 - 使用 [weak] 捕获列表避免
 */
var customerProviders: [() -> String] = []
func collectCustomerProviders(_ customerProvider: @autoclosure @escaping () -> String) {
    customerProviders.append(customerProvider)
}
collectCustomerProviders(customersInLine.remove(at: 0))
collectCustomerProviders(customersInLine.remove(at: 0))
print("Collected \(customerProviders.count) closures.")
// customerProviders 中的闭包现在可以稍后执行

// 实际应用示例
var pendingClosures: [() -> String] = []
func testFunction(ignore: @autoclosure @escaping () -> String) {
    print("Test function executed")
    // 不加 @escaping 时，编译器会报错，因为 ignore 需要逃逸，延长生命周期
    pendingClosures.append(ignore)
}

testFunction(ignore: "Hello")  // 直接传递字符串，自动包装成闭包

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 闭包是自包含的代码块，可以捕获上下文的值                    │
 │ ✅ 支持类型推断、隐式返回、简写参数名                          │
 │ ✅ 尾随闭包语法提高可读性                                    │
 │ ✅ 闭包是引用类型，注意循环引用问题                           │
 │ ✅ @escaping 标记逃逸闭包，必须显式引用 self                  │
 │ ✅ @autoclosure 自动包装表达式，实现延迟求值                   │
 │ ✅ 使用 [weak self] 或 [unowned self] 避免循环引用            │
 └─────────────────────────────────────────────────────────────┘
 */