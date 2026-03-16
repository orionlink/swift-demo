// MARK: - 控制流 - 控制转移语句
// Swift 的控制转移语句

// ====================
// continue - Swift 1.0
// ====================
// 告诉循环停止当前迭代，开始下一次迭代

let puzzleInput = "great minds think alike"
var puzzleOutput = ""

let charactersToRemove: [Character] = ["a", "e", "i", "o", "u", " "]

for character in puzzleInput {
    if charactersToRemove.contains(character) {
        continue
    }
    puzzleOutput.append(character)
}
print(puzzleOutput)  // "grtmndsthnklk"

// ====================
// break - Swift 1.0
// ====================
// 立即终止整个控制流语句

// 在循环中使用
for i in 1...100 {
    print(i)
    if i == 5 {
        break  // 循环在打印 5 后终止
    }
}

// 在 switch 中使用
let numberSymbol: Character = "三"
var possibleIntegerValue: Int?

switch numberSymbol {
case "1", "١", "一", "๑":
    possibleIntegerValue = 1
case "2", "٢", "二", "๒":
    possibleIntegerValue = 2
case "3", "٣", "三", "๓":
    possibleIntegerValue = 3
case "4", "٤", "四", "๔":
    possibleIntegerValue = 4
default:
    break  // 不做任何事
}

if let integerValue = possibleIntegerValue {
    print("The integer value of \(numberSymbol) is \(integerValue).")
}

// ====================
// fallthrough - Swift 1.0
// ====================
// 让 switch case 继续执行下一个 case（类似 C 语言的行为）

let integerToDescribe = 5
var description = "The number \(integerToDescribe) is"

switch integerToDescribe {
case 2, 3, 5, 7, 11, 13, 17, 19:
    description += " a prime number, and also"
    fallthrough
case 1...10:
    description += " between 1 and 10"
default:
    description += " something else"
}
print(description)
// "The number 5 is a prime number, and also between 1 and 10"

// 注意：fallthrough 不会检查下一个 case 的条件
let x = 10
var desc = ""

switch x {
case 10:
    desc += "ten"
    fallthrough  // 会执行 case 20 的代码！
case 20:
    desc += ", twenty"  // 即使 x 不是 20
default:
    desc += ", other"
}
print(desc)  // "ten, twenty, other"

// ====================
// 带标签的语句 - Swift 1.0
// ====================
// 语句标签用于 break 或 continue 特定的循环或 switch

// 语法：
// label name: while condition { statements }
// label name: repeat { statements } while condition
// label name: for item in items { statements }

// 示例：使用标签的嵌套循环
gameLoop: for boardRow in 0..<8 {
    boardColumn: for boardColumn in 0..<8 {
        if boardRow == 3 && boardColumn == 3 {
            print("Found the target at (\(boardRow), \(boardColumn))")
            break gameLoop  // 跳出整个游戏循环
        }
    }
}

// continue 带标签
matrix: for i in 1...5 {
    row: for j in 1...5 {
        if j == 3 {
            continue row  // 跳过当前行剩余的列
        }
        print("(\(i), \(j))", terminator: " ")
    }
    print()
}

// ====================
// return - Swift 1.0
// ====================
// 从函数中返回，可带返回值
func greet(name: String) -> String {
    if name.isEmpty {
        return "Hello, stranger!"
    }
    return "Hello, \(name)!"
}

// ====================
// throw - Swift 2.0
// ====================
// 抛出错误
enum PasswordError: Error {
    case tooShort
    case noUppercase
    case noNumber
}

func validatePassword(_ password: String) throws {
    if password.count < 8 {
        throw PasswordError.tooShort
    }
    if !password.contains(where: { $0.isUppercase }) {
        throw PasswordError.noUppercase
    }
    if !password.contains(where: { $0.isNumber }) {
        throw PasswordError.noNumber
    }
}

// ====================
// defer - Swift 2.0
// ====================
// 延迟执行，在退出当前作用域时执行
// 常用于资源清理

func processFile(filename: String) {
    print("Opening file: \(filename)")
    defer {
        print("Closing file: \(filename)")  // 无论如何都会执行
    }
    print("Processing file...")
    // 可能提前返回
    if filename.isEmpty {
        print("Error: empty filename")
        return  // defer 仍会执行
    }
    print("File processed successfully")
}

processFile(filename: "test.txt")
// Opening file: test.txt
// Processing file...
// File processed successfully
// Closing file: test.txt

// 多个 defer - 逆序执行（后进先出）
func multipleDefers() {
    defer { print("First defer") }
    defer { print("Second defer") }
    defer { print("Third defer") }
    print("Function body")
}

multipleDefers()
// Function body
// Third defer
// Second defer
// First defer

// defer 在错误处理中的应用
func fetchData(from url: String) throws {
    print("Allocating resources for \(url)")
    defer {
        print("Cleaning up resources")
    }

    if url.isEmpty {
        throw NSError(domain: "InvalidURL", code: -1, userInfo: nil)
    }

    print("Fetching data from \(url)")
}

// ====================
// #if 编译器指令 - Swift 1.0
// ====================
// 条件编译
#if DEBUG
print("Debug mode")
#else
print("Release mode")
#endif

// 检查平台
#if os(macOS)
print("Running on macOS")
#elseif os(iOS)
print("Running on iOS")
#elseif os(Linux)
print("Running on Linux")
#endif

// 检查 Swift 版本
#if swift(>=5.9)
print("Swift 5.9 or later")
#elseif swift(>=5.7)
print("Swift 5.7 or later")
#endif

// 检查编译器标志
#if DEBUG && TEST
print("Debug test mode")
#endif

// canImport 检查 - Swift 4.2
#if canImport(Foundation)
import Foundation
print("Foundation is available")
#endif

// targetEnvironment 检查 - Swift 4.2
#if targetEnvironment(simulator)
print("Running in simulator")
#else
print("Running on device")
#endif
