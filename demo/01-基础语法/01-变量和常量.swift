// MARK: - 变量和常量
// Swift 基础语法 - 变量与常量声明

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 变量与常量                                   │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. let 声明常量（不可变），var 声明变量（可变）               │
 │ 2. Swift 是类型安全的语言，编译时会进行类型检查               │
 │ 3. 支持类型推断，无需显式声明类型                             │
 │ 4. 推荐优先使用 let，只有在需要修改时才用 var                 │
 │                                                             │
 │ ⚠️ 注意事项：                                                 │
 │ - 常量必须在声明时或使用前初始化                              │
 │ - 常量的值一旦设置就不能改变（但引用类型的内容可能改变）        │
 │ - 变量名可以使用 Unicode 字符，包括中文和表情符号              │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 常量 (let) - Swift 1.0
// ====================
/*
 💡 核心概念：let 声明的常量是不可变的
 - 编译器优化：let 声明的值在编译时可能有更好的优化
 - 安全性：防止意外修改，提高代码可读性
 - 最佳实践：默认使用 let，只有需要修改时才用 var
 */
let maximumNumberOfLoginAttempts = 10
let π = 3.14159  // 可以使用 Unicode 字符作为变量名
let 你好 = "你好世界"  // 支持中文变量名
let 🐶🐮 = "dogcow"  // 甚至支持表情符号

// ====================
// 变量 (var) - Swift 1.0
// ====================
/*
 💡 核心概念：var 声明的变量可以在后续修改
 - 适用于需要多次修改的值
 - ⚠️ 性能提示：频繁修改的大型对象考虑使用引用类型（class）
 */
var currentLoginAttempt = 0
currentLoginAttempt += 1

// ====================
// 类型注解 - Swift 1.0
// ====================
/*
 💡 核心概念：显式指定变量类型
 - 当编译器无法推断类型，或需要更明确的类型时使用
 - 格式：var variableName: Type
 - ⚠️ 注意：类型注解不会在运行时影响性能，只是编译时检查
 */
var welcomeMessage: String
welcomeMessage = "Hello"

var red, green, blue: Double  // 多个同类型变量，可以合并声明

// ====================
// 延迟初始化 - Swift 1.0
// ====================
/*
 💡 核心概念：常量可以先声明后初始化
 - Swift 编译器会进行控制流分析（Definite Initialization）
 - 确保所有路径都已初始化后才能使用
 - ⚠️ 注意：常量只能初始化一次，不能重新赋值
 */
var environment = "development"
let maximumNumberOfLoginAttempts2: Int

if environment == "development" {
    maximumNumberOfLoginAttempts2 = 100
} else {
    maximumNumberOfLoginAttempts2 = 10
}
// 编译器会进行控制流分析，确保所有路径都已初始化
// print(maximumNumberOfLoginAttempts2)  // ✅ 安全使用

// ====================
// 命名规则 - Swift 1.0
// ====================
/*
 💡 核心概念：Swift 变量命名非常灵活
 - 可以使用字母、数字、下划线、Unicode 字符
 - 不能以数字开头
 - 不能包含：数学符号(+-×÷)、箭头(→←)、私有使用区域字符、制表符和换行符
 - 不能是 Swift 关键字（除非用反引号包裹）
 
 ⚠️ 最佳实践：
 - 使用有意义的名称，遵循驼峰命名法
 - 避免使用表情符号（虽然语法允许）
 - 常量和变量名应该清晰表达用途
 */
let `class` = "使用反引号可以使用保留字作为变量名"  // Swift 1.0
print(`class`)

// ====================
// 打印与字符串插值 - Swift 1.0
// ====================
/*
 💡 核心概念：字符串插值 \()
 - 在字符串中嵌入表达式：\(expression)
 - 表达式可以是变量、常量、运算或函数调用
 - 自动调用类型的 description 属性转换为字符串
 
 ⚠️ 注意事项：
 - 插值表达式不能包含未转义的双引号、反斜杠或回车符
 - 对于可选值，需要先解包或使用 ?? 提供默认值
 - 自定义类型可以通过实现 CustomStringConvertible 协议来自定义输出
 */
let apples = 3
let oranges = 5
let appleSummary = "I have \(apples) apples."
let fruitSummary = "I have \(apples + oranges) pieces of fruit."
print(appleSummary)
print(fruitSummary)

// 多行字符串插值 - Swift 4.0
/*
 💡 核心概念：多行字符串字面量
 - 使用三个双引号 """ 包裹
 - 支持换行，不需要转义符
 - 结束引号的缩进决定字符串的基准缩进
 */
let multilineString = """
I have \(apples) apples.
I have \(oranges) oranges.
Total: \(apples + oranges) fruits.
"""
print(multilineString)

// ====================
// 注释 - Swift 1.0
// ====================
/*
 💡 核心概念：Swift 支持三种注释
 1. 单行注释：// 注释内容
 2. 多行注释：/* 注释内容 */
 3. 文档注释：/// 或 /** */，支持 Markdown
 
 ⭐️ Swift 特性：多行注释可以嵌套（很多语言不支持）
 - 这使得注释大段代码更方便，即使代码中已有多行注释
 
 ⚠️ 最佳实践：
 - 使用文档注释为公开 API 编写说明
 - 保持注释与代码同步更新
 - 注释说明"为什么"而不是"是什么"
 */

// 单行注释

/*
 多行注释
 可以嵌套 - 这是 Swift 特有的
 /*
   嵌套注释
 */
 */

/// 文档注释 - Swift 1.0
/// 支持 Markdown 格式
/// - Parameter name: 参数说明
/// - Returns: 返回值说明
/// - Important: 重要提示
/// - Warning: 警告信息

// ====================
// 分号 - Swift 1.0
// ====================
/*
 💡 核心概念：Swift 分号是可选的
 - 每行一条语句时，不需要分号
 - 一行写多条语句时，必须用分号分隔
 
 ⚠️ 最佳实践：
 - 避免在一行写多条语句（降低可读性）
 - 遵循团队代码规范
 */
let cat = "🐱"; print(cat)  // 分号分隔两条语句

// ====================
// 类型别名 (typealias) - Swift 1.0
// ====================
/*
 💡 核心概念：为现有类型定义别名
 - 不会创建新类型，只是提供一个替代名称
 - 常用于：
   • 简化复杂类型名称
   • 提供更具语义化的名称
   • 平台相关的类型定义
 
 ⚠️ 注意：类型别名是编译时特性，不影响运行时
 */
typealias AudioSample = UInt16  // 为 UInt16 定义更有意义的别名
var maxAmplitudeFound = AudioSample.min  // 实际是 UInt16.min

// 更多 typealias 示例：
typealias CompletionHandler = (Bool, Error?) -> Void  // 简化闭包类型
typealias JSONDictionary = [String: Any]  // 提供语义化名称

// ====================
// 元组 (Tuple) - Swift 1.0
// ====================
/*
 💡 核心概念：元组将多个值组合成一个复合值
 - 可以包含任意数量的不同类型的值
 - 是值类型（传递时复制）
 - 常用于：
   • 函数返回多个值
   • 临时组合相关数据
   • HTTP 状态码和消息
 
 ⚠️ 注意事项：
 - 元组不适合复杂的数据结构（应该用结构体或类）
 - 元组元素可以通过索引或标签访问
 - 标签元组更具可读性
 
 🔍 元组 vs 结构体：
 - 元组：临时、简单的数据组合
 - 结构体：有命名、可复用、可扩展的数据结构
 */
let http404Error = (404, "Not Found")

// 方式1：分解元组
let (statusCode, statusMessage) = http404Error
print("The status code is \(statusCode)")

// 方式2：忽略部分值（使用下划线）
let (_, justTheStatusMessage) = http404Error
print("justTheStatusMessage: \(justTheStatusMessage)")

// 带标签的元组 - Swift 1.0
// ⭐️ 推荐：带标签的元组更具可读性
let http200Status = (statusCode: 200, description: "OK")
print("The status code is \(http200Status.statusCode)")

// 方式3：使用从零开始的索引号访问元组元素
// ⚠️ 不推荐：索引访问可读性差
print("index 0: \(http404Error.0)")  // 打印 "index 0: 404"
print("index 1: \(http404Error.1)")  // 打印 "index 1: Not Found"。

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ let 声明常量，var 声明变量                                │
 │ ✅ 优先使用 let，提高代码安全性                               │
 │ ✅ Swift 支持类型推断，也可显式指定类型                       │
 │ ✅ 变量名支持 Unicode，但应使用有意义的英文名                 │
 │ ✅ 字符串插值 \() 可嵌入任何表达式                            │
 │ ✅ 元组用于临时组合多个值                                    │
 │ ✅ typealias 为类型创建别名                                  │
 └─────────────────────────────────────────────────────────────┘
 */
