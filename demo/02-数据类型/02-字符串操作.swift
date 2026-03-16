// MARK: - 字符串操作
// 字符串索引、截取、比较等操作

// ====================
// 字符串索引 - Swift 1.0
// ====================
let greeting = "Guten Tag!"
// Swift 字符串不支持整数索引，因为 Unicode 字符宽度不一

// 使用 String.Index
let startIndex = greeting.startIndex  // 第一个字符的索引
let endIndex = greeting.endIndex      // 结束位置（不是最后一个字符！）

// 访问字符
print(greeting[startIndex])  // "G"

// 使用 index(after:) 和 index(before:)
let secondIndex = greeting.index(after: startIndex)
print(greeting[secondIndex])  // "u"

// 使用 index(_:offsetBy:) 偏移
let index = greeting.index(startIndex, offsetBy: 7)
print(greeting[index])  // "a"

// 安全访问（避免越界）
if let safeIndex = greeting.index(startIndex, offsetBy: 20, limitedBy: endIndex) {
    print(greeting[safeIndex])
} else {
    print("Index out of range")
}

// ====================
// 字符串范围 - Swift 1.0
// ====================
let range = greeting.index(greeting.startIndex, offsetBy: 0)..<greeting.index(greeting.startIndex, offsetBy: 5)
print(greeting[range])  // "Guten"

// ====================
// 插入和删除 - Swift 1.0
// ====================
var welcomeStr = "hello"

// 在指定位置插入字符
welcomeStr.insert("!", at: welcomeStr.endIndex)
// "hello!"

// 在指定位置插入字符串
welcomeStr.insert(contentsOf: " there", at: welcomeStr.index(before: welcomeStr.endIndex))
// "hello there!"

// 删除指定位置的字符
welcomeStr.remove(at: welcomeStr.index(before: welcomeStr.endIndex))
// "hello there"

// 删除范围
let rangeToRemove = welcomeStr.index(welcomeStr.endIndex, offsetBy: -6)..<welcomeStr.endIndex
welcomeStr.removeSubrange(rangeToRemove)
// "hello"

// ====================
// 子字符串 - Swift 4.0
// ====================
// Substring 类型：字符串的切片，共享原字符串的内存
let longText = "Hello, world!"
let firstComma = longText.firstIndex(of: ",") ?? longText.endIndex
let substring = longText[longText.startIndex..<firstComma]  // Substring 类型
// "Hello"

// Substring 可以转为 String
let newString = String(substring)  // 创建独立副本

// 注意：Substring 是临时使用的，长期存储应转为 String

// ====================
// 字符串比较 - Swift 1.0
// ====================
// 字符串相等比较（规范等价）
let quotation = "We're a lot alike, you and I."
let sameQuotation = "We're a lot alike, you and I."
print(quotation == sameQuotation)  // true

// Unicode 规范等价
let eAcute = "\u{E9}"                              // é
let combinedEAcute = "\u{65}\u{301}"               // e + ´
print(eAcute == combinedEAcute)  // true

// 前缀和后缀检查
let romeoAndJuliet = [
    "Act 1 Scene 1: Verona, A public place",
    "Act 1 Scene 2: Capulet's mansion",
    "Act 1 Scene 3: A room in Capulet's mansion",
    "Act 1 Scene 4: A street outside Capulet's mansion",
    "Act 1 Scene 5: The Great Hall in Capulet's mansion",
    "Act 2 Scene 1: Outside Capulet's mansion",
    "Act 2 Scene 2: Capulet's orchard",
    "Act 2 Scene 3: Outside Friar Lawrence's cell",
    "Act 2 Scene 4: A street in Verona",
    "Act 2 Scene 5: Capulet's mansion",
    "Act 2 Scene 6: Friar Lawrence's cell"
]

var act1SceneCount = 0
for scene in romeoAndJuliet {
    if scene.hasPrefix("Act 1 ") {
        act1SceneCount += 1
    }
}
print("There are \(act1SceneCount) scenes in Act 1")

var mansionCount = 0
for scene in romeoAndJuliet {
    if scene.hasSuffix("Capulet's mansion") {
        mansionCount += 1
    }
}
print("\(mansionCount) mansion scenes")

// ====================
// 字符串视图 - Swift 1.0
// ====================
let dogString = "Dog‼🐶"

// UTF-8 视图
print("UTF-8 Views:")
for codeUnit in dogString.utf8 {
    print("\(codeUnit) ", terminator: "")
}
print()

// UTF-16 视图
print("UTF-16 Views:")
for codeUnit in dogString.utf16 {
    print("\(codeUnit) ", terminator: "")
}
print()

// Unicode 标量视图
print("Unicode Scalar Views:")
for scalar in dogString.unicodeScalars {
    print("\(scalar.value) ", terminator: "")
}
print()

// ====================
// 字符串常用方法 - Swift 1.0+
// ====================
let sampleText = "  Hello, Swift 6.0!  "

// 大小写转换
print(sampleText.uppercased())  // "  HELLO, SWIFT 6.0!  " 全部大写
print(sampleText.lowercased())  // "  hello, swift 6.0!  " 全部小写
print(sampleText.capitalized)   // "  Hello, Swift 6.0!  " 首字母大写

// 去除空白
print(sampleText.trimmingCharacters(in: .whitespaces))  // "Hello, Swift 6.0!"

// 分割
let fruits = "apple,banana,orange"
let fruitArray = fruits.split(separator: ",")  // ["apple", "banana", "orange"]

// 替换 - Swift 1.0
var text = "Hello, Objective-C!"
if let range = text.range(of: "Objective-C") {
    text.replaceSubrange(range, with: "Swift")
}
print(text)  // "Hello, Swift!"

// 替换所有匹配 - Swift 5.0+
let replaced = "Hello, Swift! Swift is great!".replacingOccurrences(of: "Swift", with: "World")
print(replaced)  // "Hello, World! World is great!"

// 包含检查
let sentence = "The quick brown fox jumps over the lazy dog"
print(sentence.contains("fox"))        // true
print(sentence.hasPrefix("The"))       // true
print(sentence.hasSuffix("dog"))       // true

// ====================
// 正则表达式 - Swift 5.7
// ====================
import Foundation

let emailPattern = #"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"#
let emailRegex = try Regex(emailPattern)

let testEmail = "user@example.com"
if testEmail.wholeMatch(of: emailRegex) != nil {
    print("Valid email format")
}

// 使用正则查找
let text2 = "My phone is 123-456-7890"
let phonePattern = #"\d{3}-\d{3}-\d{4}"#
if let range = text2.range(of: phonePattern, options: .regularExpression) {
    print("Found phone: \(text2[range])")
}

// Regex 字面量语法 - Swift 5.7
let digits = try Regex(#"\d+"#)
let result = "abc123def".firstMatch(of: digits)
print(result?.0 ?? "no match")  // "123"
