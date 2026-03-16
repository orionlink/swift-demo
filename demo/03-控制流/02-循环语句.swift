// MARK: - 控制流 - 循环语句
// Swift 提供多种循环结构

// ====================
// for-in 循环 - Swift 1.0
// ====================
// 遍历数组
let names = ["Anna", "Alex", "Brian", "Jack"]
for name in names {
    print("Hello, \(name)!")
}

// 遍历字典
let numberOfLegs = ["spider": 8, "ant": 6, "cat": 4]
for (animalName, legCount) in numberOfLegs {
    print("\(animalName)s have \(legCount) legs")
}

// 遍历区间
for index in 1...5 {
    print("\(index) times 5 is \(index * 5)")
}

// 忽略循环变量
let base = 3
let power = 10
var answer = 1
for _ in 1...power {
    answer *= base
}
print("\(base) to the power of \(power) is \(answer)")

// 半开区间
let minutes = 60
for tickMark in 0..<minutes {
    // 每分钟的刻度 (0 到 59)
}

// ====================
// stride - Swift 1.0
// ====================
// stride(from:to:by:) - 不包含终点
let minuteInterval = 5 /// 间隔
for tickMark in stride(from: 0, to: minutes, by: minuteInterval) {
    print(tickMark, terminator: " ")
}
print()  // 0 5 10 15 20 25 30 35 40 45 50 55

// stride(from:through:by:) - 包含终点
let hours = 12
let hourInterval = 3
for tickMark in stride(from: 3, through: hours, by: hourInterval) {
    print(tickMark, terminator: " ")
}
print()  // 3 6 9 12

// ====================
// while 循环 - Swift 1.0
// ====================
// 条件为 true 时持续执行
var countdown = 5
while countdown > 0 {
    print("\(countdown)...")
    countdown -= 1
}
print("Liftoff!")

// 蛇梯棋游戏示例
let finalSquare = 25
var board = [Int](repeating: 0, count: finalSquare + 1)
board[03] = +08; board[06] = +11; board[09] = +09; board[10] = +02
board[14] = -10; board[19] = -11; board[22] = -02; board[24] = +08

var square = 0
var diceRoll = 0

while square < finalSquare {
    diceRoll += 1
    if diceRoll == 7 { diceRoll = 1 }
    square += diceRoll
    if square < board.count {
        square += board[square]
    }
}
print("Game over!")

// ====================
// repeat-while 循环 - Swift 2.0
// ====================
// 至少执行一次，然后检查条件
// (类似其他语言的 do-while)

var count = 0
repeat {
    print("Count: \(count)")
    count += 1
} while count < 3

// 蛇梯棋游戏使用 repeat-while
square = 0
diceRoll = 0

repeat {
    // 移动到上一轮的位置
    square += board[square]
    // 掷骰子
    diceRoll += 1
    if diceRoll == 7 { diceRoll = 1 }
    // 移动
    square += diceRoll
} while square < finalSquare
print("Game over!")

// ====================
// 循环控制语句 - Swift 1.0
// ====================
// continue - 跳过当前迭代，继续下一次
for i in 1...10 {
    if i % 2 == 0 {
        continue  // 跳过偶数
    }
    print(i, terminator: " ")  // 1 3 5 7 9
}
print()

// break - 立即终止循环
for i in 1...100 {
    if i > 5 {
        break  // 超过 5 就停止
    }
    print(i, terminator: " ")  // 1 2 3 4 5
}
print()

// ====================
// 带标签的循环控制 - Swift 1.0
// ====================
// 用于在嵌套循环中精确控制
outerLoop: for i in 1...3 {
    innerLoop: for j in 1...3 {
        if i == 2 && j == 2 {
            break outerLoop  // 直接跳出外层循环
        }
        print("(\(i), \(j))")
    }
}

// continue 带标签
var found = false
searchLoop: for i in 1...10 {
    for j in 1...10 {
        if i * j == 25 {
            print("Found: \(i) * \(j) = 25")
            found = true
            break searchLoop
        }
    }
}

// ====================
// for 循环与 where 子句 - Swift 1.0
// ====================
for i in 1...100 where i % 15 == 0 {
    print("FizzBuzz: \(i)")
}

// ====================
// 遍历枚举 - Swift 1.0
// ====================
enum Weekday: CaseIterable {
    case monday, tuesday, wednesday, thursday, friday, saturday, sunday
}

// CaseIterable - Swift 4.2
for day in Weekday.allCases {
    print(day)
}

// ====================
// 集合的 forEach - Swift 1.0
// ====================
// forEach 与 for-in 的区别：不能使用 break/continue
let numbers = [1, 2, 3, 4, 5]
numbers.forEach { number in
    print(number)
}

// ====================
// 惰性序列 - Swift 1.0
// ====================
// lazy 创建惰性序列，只在需要时计算
let lazyNumbers = (1...100).lazy.map { $0 * $0 }
for num in lazyNumbers.prefix(5) {  // 只计算前 5 个
    print(num)  // 1, 4, 9, 16, 25
}
