import Foundation

// var number: Int? = nil
// number = 100
// if let number = number
// {
//     let package = number
//     print(package)
// }

// var number1: Int? = 124
// let package1 = number1!
// print(package1)


// let possibleNumber = "123"
// let convertedNumber = Int(possibleNumber)


// number = convertedNumber!


// guard let number = convertedNumber else {
//     print("The number was invalid")
//     fatalError("The number was invalid")
// }
// // fatalError("The number was invalid")

// let possibleString: String? = "An optional string."
// let forcedString: String = possibleString! // 需要显式解包
// print(forcedString)


// let assumedString: String! = "An implicitly unwrapped optional string."
// print(assumedString)
// // 不加String类型注解，implicitString 就是可选值了
// let implicitString: String = assumedString // 隐式解包
// print(implicitString)

// // 声明时用 ! 而不是 ?
// var name: String! = "Taylor"
// print(name)  // 输出optional类型

// name = nil
// print(name)  // 不崩溃！输出 nil
// // ❌ 以下会崩溃：
// // print(name.count)          // 💥 崩溃！访问属性
// // print(name.uppercased())   // 💥 崩溃！调用方法
// // let x: String = name       // 💥 崩溃！隐式解包赋值给非可选

// // // 该断言失败的原因是 -3 并不 >= 0。
// let age = -3
// // precondition(age >= 0, "A person's age can't be less than zero.")
// // assert(age >= 0, "A person's age can't be less than zero.")


// let minusSix = -6
// let alsoMinusSix = -minusSix  // alsoMinusSix 等于 6, +minusSix == -6 
// print("alsoMinusSix: \(alsoMinusSix)")

// let names = ["Anna", "Alex", "Brian", "Jack"] 
// let count = names.count
// for i in 0..<count {
//     print("第 \(i + 1) 个人叫 \(names[i])")
// }

// // 正确
// // for name in names[2...] { print(name) }
// // for name in names[...3] { print(name) }
// for i in 0..<names.count { print(names[i]) }
// // 错误，但由于 Swift 语法规定，
// // 单侧区间（如 2...）是不可直接遍历的，
// // 因为它没有终点，编译器不知道什么时候停。
// // for i in [2...] { print(names[i]) }
// // for i in [...3] { print(names[i]) }


let quotation = """
The White Rabbit put on his spectacles.   "Where shall I begin,
please your Majesty?" he asked.

"Begin at the beginning," the King said gravely, "and go on
till you come to the end; then stop."
"""
print(quotation)

let softWrappedQuotation = """
The White Rabbit put on his spectacles.  "Where shall I begin, \
please your Majesty?" he asked.

"Begin at the beginning," the King said gravely, "and go on \
till you come to the end; then stop."
"""
print(softWrappedQuotation)

// 情况 1：结束引号无缩进
let str1 = """
    Hello
    World
"""
print(str1)
// 结果: "    Hello\n    World"（保留所有空格）

// 情况 2：结束引号有缩进
let str2 = """
    Hello
    World
    """
print(str2)

func makeHTML() {
    let html = """
        <html>
            <body>
                Hello
            </body>
        </html>
        """
    print(html)
}
makeHTML()

let threeMoreDoubleQuotationMarks = #"""
Here are three more double quotes: """
"""#
print(threeMoreDoubleQuotationMarks)

let catCharacters: [Character] = ["C", "a", "t", "!", "🐱"]
let catString = String(catCharacters)
print(catString)
// 打印 "Cat!🐱"。

let exclamationMark: Character = "!"
let string1 = "hello"
let string2 = " there"
var welcome = string1 + string2
welcome.append(exclamationMark)
print(welcome)


let badStart = """
    one
    two
    """
let end = """
    three
    """
print(badStart + end)
// 打印两行:
// one
// twothree


let goodStart = """
    one
    two\n
    """
print(goodStart + end)
// 打印三行:
// one
// two
// three

print("\n\n")

let greeting = "Guten Tag!"
// start在0，end不在范围，在10，所以end的前面(before)就是 !
print(greeting.startIndex)
print(greeting.endIndex)
print(greeting[greeting.startIndex])
// G
print(greeting[greeting.index(before: greeting.endIndex)])
// !
print(greeting[greeting.index(after: greeting.startIndex)])
// u
let index = greeting.index(greeting.startIndex, offsetBy: 7)
print(greeting[index])
// a

for index in greeting.indices {
    print("\(greeting[index])", terminator: "")
}
print(" ", terminator: "")
// terminator: "\n" 是默认参数, terminator: "" 就是不换行
for char in greeting {
    print("\(char)", terminator: "")
}

var welcome1 = "hello"
welcome1.insert("!", at: welcome1.endIndex)
// welcome1 变量现在等于 "hello!"
print(welcome1)

welcome1.insert(contentsOf: " there", at: welcome1.index(before: welcome1.endIndex))
print(welcome1)
// welcome1 变量现在等于 "hello there!"

welcome1.remove(at: welcome1.index(before: welcome1.endIndex))
// welcome1 现在等于 "hello there"
print(welcome1)

let range = welcome1.index(welcome1.endIndex, offsetBy: -6)..<welcome1.endIndex
welcome1.removeSubrange(range)
// welcome1 现在等于 "hello"
print(welcome1)

let greeting1 = "Hello, world!"
// firstIndex(of: ",")找到第一个 of: 指定的字符，没找到就等于end
let index1 = greeting1.firstIndex(of: "o") ?? greeting1.endIndex
let beginning = greeting1[..<index1]
print("sub string: \(beginning)")

// 把结果转化为 String 以便长期存储。
let newString = String(beginning)

// 1. 使用 range(of:) 查找子串的范围
if let range = greeting1.range(of: "or") {
    // range.lowerBound 就是 "or" 中 'o' 的位置
    let index1 = range.lowerBound
    let beginning = greeting1[..<index1]
    print("sub string: \(beginning)") // 输出: "Hell"
    
    let newString = String(beginning)
} else {
    // 没找到的情况
    print(greeting1)
}


func function(a: Int = 10, b: Double = 20.5, c: String = "aaa") {
    print("a: \(a), b: \(b), c: \(c)")
}

function(b: 15.0, )

