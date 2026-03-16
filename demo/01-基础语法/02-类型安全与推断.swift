// MARK: - 类型安全与类型推断
// Swift 是类型安全的语言

// ====================
// 类型推断 - Swift 1.0
// ====================
// Swift 编译器会在编译时推断变量类型

let meaningOfLife = 42        // 推断为 Int
let pi = 3.14159              // 推断为 Double
let anotherPi = 3 + 0.14159   // 推断为 Double（表达式中有浮点数）

let str = "Hello"             // 推断为 String
let flag = true               // 推断为 Bool

// ====================
// 默认类型推导规则 - Swift 1.0
// ====================
// 整数字面量 → Int
let integer = 42

// 浮点字面量 → Double（不是 Float！）
let floatingPoint = 3.14

// 布尔字面量 → Bool
let boolean = true

// 字符串字面量 → String
let string = "text"

// 数组字面量 → [Element]
let numbers = [1, 2, 3]       // [Int]

// 字典字面量 → [Key: Value]
let dict = ["a": 1]           // [String: Int]

// ====================
// 显式类型指定 - Swift 1.0
// ====================
let explicitDouble: Double = 70
let explicitFloat: Float = 3.14
let explicitInt64: Int64 = 100

// ====================
// 数值类型转换 - Swift 1.0
// ====================
// 必须显式转换，Swift 不会隐式转换

let twoThousand: UInt16 = 2_000 // 这个是2000
let one: UInt8 = 1
let twoThousandAndOne = twoThousand + UInt16(one)  // 显式转换

// 整数与浮点数转换
let three = 3
let pointOneFourOneFiveNine = 0.14159
let piFromConversion = Double(three) + pointOneFourOneFiveNine  // 3.14159

// 浮点数转整数（截断）
let integerPi = Int(piFromConversion)  // 3

// ====================
// 整数类型 - Swift 1.0
// ====================
// 有符号整数：Int8, Int16, Int32, Int64, Int
// 无符号整数：UInt8, UInt16, UInt32, UInt64, UInt

// 推荐使用 Int，除非特定需求
let minValue = UInt8.min   // 0
let maxValue = UInt8.max   // 255

// Int 在 32 位系统上是 Int32，64 位系统上是 Int64
let intMax = Int.max

// ====================
// 浮点数类型 - Swift 1.0
// ====================
// Double: 64 位浮点数，至少 15 位精度（推荐使用）
// Float: 32 位浮点数，至少 6 位精度

let d: Double = 3.14159265358979323846  // 高精度
let f: Float = 3.1415927                 // 有限精度

// ====================
// 128 位整数 - Swift 6.0
// ====================
// Swift 6.0 新增 Int128 和 UInt128 类型
let largeNumber: Int128 = 170141183460469231731687303715884105727
let unsignedLarge: UInt128 = 340282366920938463463374607431768211455

print("Int128 max: \(Int128.max)")
print("UInt128 max: \(UInt128.max)")

// ====================
// 布尔类型 - Swift 1.0
// ====================
let orangesAreOrange = true
let turnipsAreDelicious = false

// 类型安全：不能用非布尔值代替布尔条件
// let i = 1
// if i { }  // ❌ 编译错误！Swift 不会隐式将 Int 转换为 Bool
let i = 1
if i == 1 { }  // ✅ 正确

// ====================
// 类型检查 - Swift 1.0
// ====================
// 使用 type(of) 获取动态类型
let someValue = 42
print(type(of: someValue))  // Int

// 使用 is 检查类型
let anyValue: Any = "hello"
if anyValue is String {
    print("是字符串")
}
