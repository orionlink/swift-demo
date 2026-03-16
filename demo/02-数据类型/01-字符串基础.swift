// MARK: - 字符串和字符
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 字符串                                      │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. String 是值类型（值语义），传递时会复制                    │
 │ 2. Swift 字符串是 Unicode 安全的                             │
 │ 3. String 是 Character 的集合                               │
 │ 4. 字符串不支持整数下标访问（因为 Unicode 字符长度不固定）     │
 │                                                             │
 │ ⚠️ 重要概念：                                                │
 │ - Swift 3 开始，string[0] 不再合法                          │
 │ - 必须使用 String.Index 进行索引操作                         │
 │ - 使用 .indices 遍历所有有效索引                             │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 字符串字面量 - Swift 1.0
// ====================
let someString = "Some string literal value"

// ====================
// 初始化空字符串 - Swift 1.0
// ====================
/*
 💡 两种创建空字符串的方式等价
 - isEmpty 属性检查字符串是否为空
 - 性能相同，选择更清晰的写法
 */
var emptyString = ""               // 空字符串字面量
var anotherEmptyString = String()  // 初始化器

// 检查是否为空
if emptyString.isEmpty {
    print("Nothing to see here")
}

// ====================
// 字符串可变性 - Swift 1.0
// ====================
/*
 💡 核心概念：字符串的可变性由 var/let 决定
 - var：可修改（可变字符串）
 - let：不可修改（不可变字符串）
 
 ⚠️ 与 Objective-C 的区别：
 - ObjC 中 NSString（不可变）vs NSMutableString（可变）
 - Swift 中统一为 String，通过 var/let 控制可变性
 */
var variableString = "Horse"
variableString += " and carriage"  // ✅ var 可以修改
// variableString 现在是 "Horse and carriage"

let constantString = "Highlander"
// constantString += " and another Highlander"  // ❌ let 不能修改

// ====================
// 字符串是值类型 - Swift 1.0
// ====================
/*
 💡 核心概念：Swift String 是值类型（Value Type）
 - 传递字符串时会创建副本（Copy on Write 优化）
 - 修改副本不会影响原始字符串
 - 与 ObjC 的 NSString（引用类型）不同
 
 ⚠️ 性能优化：
 - Swift 使用 Copy on Write（写时复制）
 - 只有在真正修改时才会复制
 - 大多数情况下，值类型的性能与引用类型相当
 */
func modifyString(_ str: String) -> String {
    var mutable = str
    mutable += " modified"
    return mutable
}
let original = "original"
let modified = modifyString(original)
print(original)   // "original" - 未被修改
print(modified)   // "original modified"

// ====================
// 字符 (Character) - Swift 1.0
// ====================
/*
 💡 核心概念：Character 表示单个 Unicode 字符
 - 一个 Character 可能由多个 Unicode 标量组成
 - 例如：é 可以是单个标量 U+00E9，也可以是 e + 组合重音 U+0301
 
 ⚠️ 注意：
 - Character 类型需要显式声明（否则推断为 String）
 - 字符串的 count 可能与字符数不同（因为组合字符）
 */
let exclamationMark: Character = "!"

// 从字符数组创建字符串
let catCharacters: [Character] = ["C", "A", "T", "!", "🐱"]
let catString = String(catCharacters)
print(catString)  // "CAT!🐱"

// ====================
// 字符串拼接 - Swift 1.0
// ====================
/*
 💡 核心概念：多种拼接字符串的方式
 - + 运算符：创建新字符串
 - += 运算符：在原字符串上追加
 - append() 方法：追加字符或字符串
 
 ⚠️ 性能提示：
 - 大量拼接操作考虑使用数组 join 或 String Interpolation
 - 避免在循环中频繁使用 += 拼接
 */
let string1 = "hello"
let string2 = " there"
var welcome = string1 + string2  // "hello there"

// 使用 += 追加
var instruction = "look over"
instruction += string2  // "look over there"

// 使用 append 方法追加字符
welcome.append(exclamationMark)  // "hello there!"

// ====================
// 字符串插值 - Swift 1.0
// ====================
/*
 💡 核心概念：字符串插值 \()
 - 在字符串中嵌入任意表达式的值
 - 自动调用类型的 String(describing:) 初始化器
 - 最常用的字符串构建方式
 
 ⚠️ 注意事项：
 - 插值表达式不能包含未转义的换行符
 - 对于可选值，考虑使用 ?? 提供默认值避免显示 "Optional(...)"
 - 自定义类型实现 CustomStringConvertible 协议可自定义输出
 */
let multiplier = 3
let message = "\(multiplier) times 2.5 is \(Double(multiplier) * 2.5)"
// "3 times 2.5 is 7.5"

// 插值中可以使用表达式
print("6 x 7 = \(6 * 7)")  // "6 x 7 = 42"

// 插值中打印值 - Swift 5.3
let name = "Taylor"
print("Hello, \(name)!")

// 使用 NumberFormatter 进行格式化 - Swift 1.0
import Foundation
let formatter = NumberFormatter()
formatter.minimumFractionDigits = 2
formatter.maximumFractionDigits = 2
let price = 19.99
if let formatted = formatter.string(from: NSNumber(value: price)) {
    print("Price: \(formatted)")
}

// ====================
// 多行字符串 - Swift 4.0
// ====================
/*
 💡 核心概念：使用三个双引号创建多行字符串
 - 开始和结束的 """ 各占一行
 - 结束引号的缩进决定字符串的基准缩进
 - 支持换行，无需转义
 
 ⚠️ 注意事项：
 - 开始 """ 后必须换行
 - 结束 """ 前的空白会被去除
 - 行尾的空白会被自动去除（如需保留，使用转义）
 */
let softWrappedQuotation = """
The White Rabbit put on his spectacles.  "Where shall I begin,
please your Majesty?" he asked.

"Begin at the beginning," the King said gravely, "and go on
till you come to the end; then stop."
"""

// 多行字符串的缩进处理
// 结束引号的缩进决定字符串的基准缩进
let linesWithIndentation = """
    This line doesn't begin with whitespace.
        This line begins with four spaces.
    This line doesn't begin with whitespace.
    """

// ====================
// 扩展字符串分隔符 - Swift 5.0
// ====================
/*
 💡 核心概念：使用 # 包裹字符串，禁用转义
 - #"..."# 或 #"""..."""# 包裹
 - 反斜杠和双引号不再需要转义
 - 正则表达式、文件路径等场景特别有用
 
 ⚠️ 在扩展分隔符中使用插值：
 - 需要写 \#(expression) 而不是 \(expression)
 - 增加 # 的数量可以匹配字符串中的 #
 */
let normalMultiline = """
Line 1
Line 2
"""

// 需要字面反斜杠时使用扩展分隔符
let rawString = #"Line 1\nLine 2"#  // 字面 \n，不是换行

// 扩展分隔符 - Swift 5.0
let rawMultiline = #"""
This is a "raw" string literal.
\n is not a newline, it's literal backslash-n.
"""#

// 在扩展分隔符中使用插值
let score = 85
let rawWithInterpolation = #"The score is \#(score)"#  // Swift 5.0

// 更多 # 号增强转义（当字符串中包含 # 时）
let hashInString = ##"This has a # in it"##

// ====================
// 特殊字符 - Swift 1.0
// ====================
/*
 💡 核心概念：转义字符
 - 特殊字符使用反斜杠 \ 转义
 - Unicode 标量使用 \u{n} 表示
 
 📋 常用转义字符：
 - \0  空字符（Null Character）
 - \\  反斜杠
 - \t  水平制表符（Tab）
 - \n  换行符（Line Feed）
 - \r  回车符（Carriage Return）
 - \"  双引号
 - \'  单引号
 - \u{n}  Unicode 标量，n 为 1-8 位十六进制数
 */
let wiseWords = "\"Imagination is more important than knowledge\" - Einstein"
let dollarSign = "\u{24}"        // $, Unicode 标量 U+0024
let blackHeart = "\u{2665}"      // ♥, Unicode 标量 U+2665
let sparklingHeart = "\u{1F496}" // 💖, Unicode 标量 U+1F496

// ====================
// Unicode - Swift 1.0
// ====================
/*
 💡 核心概念：Swift 字符串是 Unicode 安全的
 - String 由 Unicode 标量（Unicode Scalar）组成
 - 支持 Unicode 规范等价（Canonical Equivalence）
 - 一个 Character 可能由多个 Unicode 标量组成
 
 ⚠️ 重要：字符串索引
 - Swift 3 后不支持整数下标访问（string[0] ❌）
 - 必须使用 String.Index
 - 原因：Unicode 字符长度不固定，无法 O(1) 访问
 
 🔍 三种视图：
 - unicodeScalars：Unicode 标量视图
 - utf16：UTF-16 编码单元视图
 - utf8：UTF-8 编码单元视图
 */
let greeting = "Guten Tag!"
// greeting[0]  // ❌ Swift 3 后不支持整数下标

// 字符串由 Unicode 标量组成
let cafe = "Café"
for scalar in cafe.unicodeScalars {
    print("\(scalar) - U+\(String(scalar.value, radix: 16, uppercase: true))")
}
// C - U+43
// a - U+61
// f - U+66
// é - U+E9

// 组合字符示例
/*
 💡 核心概念：Unicode 规范等价
 - 不同的 Unicode 组合可能表示相同的字符
 - é 可以是：
   • 单个标量 U+00E9
   • e (U+0065) + 组合重音符 (U+0301)
 - Swift 使用规范等价判断相等性
 */
let eAcute: Character = "\u{E9}"                         // é（单个标量）
let combinedEAcute: Character = "\u{65}\u{301}"          // e + combining accent（组合）
// 两个字符看起来一样，但底层组成不同
print(eAcute == combinedEAcute)  // true (规范等价)

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ String 是值类型，使用 Copy on Write 优化                  │
 │ ✅ 使用 var/let 控制可变性                                   │
 │ ✅ 字符串插值 \() 是构建字符串的首选方式                      │
 │ ✅ 多行字符串用 """ 包裹，Swift 5.0+ 支持 # 扩展分隔符        │
 │ ✅ Swift 字符串是 Unicode 安全的                             │
 │ ✅ 不支持整数下标，必须使用 String.Index                      │
 │ ✅ 一个 Character 可能由多个 Unicode 标量组成                 │
 └─────────────────────────────────────────────────────────────┘
 */
