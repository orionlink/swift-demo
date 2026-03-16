// MARK: - 控制流 - 条件语句
// Swift 提供多种条件控制语句

// ====================
// if 语句 - Swift 1.0
// ====================
var temperatureInFahrenheit = 30

if temperatureInFahrenheit <= 32 {
    print("It's very cold. Consider wearing a scarf.")
}

// if-else
temperatureInFahrenheit = 40
if temperatureInFahrenheit <= 32 {
    print("It's very cold. Consider wearing a scarf.")
} else {
    print("It's not that cold. Wear a t-shirt.")
}

// if-else if-else
temperatureInFahrenheit = 90
if temperatureInFahrenheit <= 32 {
    print("It's very cold. Consider wearing a scarf.")
} else if temperatureInFahrenheit >= 86 {
    print("It's really warm. Don't forget to wear sunscreen.")
} else {
    print("It's not that cold. Wear a t-shirt.")
}

// ====================
// if 表达式 - Swift 5.9
// ====================
// Swift 5.9 允许 if 作为表达式使用
let freezing = if temperatureInFahrenheit <= 32 { "cold" } else { "warm" }
print("It's \(freezing)")

// 用于初始化常量
let weatherAdvice = if temperatureInFahrenheit > 100 {
    "It's extremely hot!"
} else if temperatureInFahrenheit < 0 {
    "It's freezing!"
} else {
    "It's comfortable."
}

// ====================
// guard 语句 - Swift 2.0
// ====================
// guard 用于提前退出，条件为 false 时执行 else 分支
func greet(person: [String: String]) {
    guard let name = person["name"] else {
        return
    }
    print("Hello \(name)!")

    guard let location = person["location"] else {
        print("I hope the weather is nice near you.")
        return
    }
    print("I hope the weather is nice in \(location).")
}

greet(person: ["name": "John"])
greet(person: ["name": "Jane", "location": "Cupertino"])

// guard 表达式 - Swift 5.9
func process(value: Int?) -> String {
    guard let unwrapped = value, unwrapped > 0 else {
        return "Invalid"
    }
    return "Value: \(unwrapped)"
}

// ====================
// switch 语句 - Swift 1.0
// ====================
// Swift 的 switch 不需要 break，默认不会贯穿
let someCharacter: Character = "z"

switch someCharacter {
case "a":
    print("The first letter of the alphabet")
case "z":
    print("The last letter of the alphabet")
default:
    print("Some other character")
}

// 没有隐式贯穿
let anotherCharacter: Character = "a"
switch anotherCharacter {
case "a":  // 不会匹配！case 体为空
    print("The letter a")  // 编译警告
default:
    print("Not the letter a")
}

// ====================
// switch - 复合匹配 - Swift 1.0
// ====================
let anotherCharacter2: Character = "a"
switch anotherCharacter2 {
case "a", "A":  // 多个值用逗号分隔
    print("The letter A")
default:
    print("Not the letter A")
}

// 匹配元组
let somePoint = (1, 1)
switch somePoint {
case (0, 0):
    print("\(somePoint) is at the origin")
case (_, 0):
    print("\(somePoint) is on the x-axis")
case (0, _):
    print("\(somePoint) is on the y-axis")
case (-2...2, -2...2):
    print("\(somePoint) is inside the box")
default:
    print("\(somePoint) is outside of the box")
}

// ====================
// switch - 值绑定 - Swift 1.0
// ====================
let anotherPoint = (2, 0)
switch anotherPoint {
case (let x, 0):
    print("on the x-axis with an x value of \(x)")
case (0, let y):
    print("on the y-axis with a y value of \(y)")
case let (x, y):
    print("somewhere else at (\(x), \(y))")
}

// ====================
// switch - where 子句 - Swift 1.0
// ====================
let yetAnotherPoint = (1, -1)
switch yetAnotherPoint {
case let (x, y) where x == y:
    print("(\(x), \(y)) is on the line x == y")
case let (x, y) where x == -y:
    print("(\(x), \(y)) is on the line x == -y")
case let (x, y):
    print("(\(x), \(y)) is some other point")
}

// ====================
// switch - 区间匹配 - Swift 1.0
// ====================
let approximateCount = 62
let countedThings = "moons orbiting Saturn"
let naturalCount: String

switch approximateCount {
case 0:
    naturalCount = "no"
case 1..<5:
    naturalCount = "a few"
case 5..<12:
    naturalCount = "several"
case 12..<100:
    naturalCount = "dozens of"
case 100..<1000:
    naturalCount = "hundreds of"
default:
    naturalCount = "many"
}
print("There are \(naturalCount) \(countedThings).")

// ====================
// switch - 枚举匹配 - Swift 1.0
// ====================
enum Direction {
    case north, south, east, west
}

let compass = Direction.north

switch compass {
case .north:
    print("Lots of planets have a north")
case .south:
    print("Watch out for penguins")
case .east:
    print("Where the sun rises")
case .west:
    print("Where the skies are blue")
}

// ====================
// switch - fallthrough - Swift 1.0
// ====================
// 使用 fallthrough 关键字显式贯穿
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

// ====================
// 带标签的语句 - Swift 1.0
// ====================
// 用于在嵌套循环或 switch 中控制流程
let finalSquare = 25
var board = [Int](repeating: 0, count: finalSquare + 1)
board[03] = +08; board[06] = +11; board[09] = +09; board[10] = +02
board[14] = -10; board[19] = -11; board[22] = -02; board[24] = +08

var square = 0
var diceRoll = 0

gameLoop: while square != finalSquare {
    diceRoll += 1
    if diceRoll == 7 { diceRoll = 1 }

    switch square + diceRoll {
    case finalSquare:
        break gameLoop  // 跳出 while 循环
    case let newSquare where newSquare > finalSquare:
        continue gameLoop  // 继续 while 循环
    default:
        square += diceRoll
        square += board[square]
    }
}
print("Game over!")

// ====================
// 三元条件运算符 - Swift 1.0
// ====================
let contentHeight = 40
let hasHeader = true
let rowHeight = contentHeight + (hasHeader ? 50 : 20)
print(rowHeight)  // 90

// ====================
// 空合并运算符 - Swift 1.0
// ====================
let defaultColorName = "red"
var userDefinedColorName: String?  // 默认为 nil

let colorNameToUse = userDefinedColorName ?? defaultColorName
print(colorNameToUse)  // "red"

userDefinedColorName = "green"
let colorNameToUse2 = userDefinedColorName ?? defaultColorName
print(colorNameToUse2)  // "green"
