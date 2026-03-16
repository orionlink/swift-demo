// MARK: - 高级运算符
// Swift 的高级运算符特性

// ====================
// 位运算符 - Swift 1.0
// ====================

/// 按位取反 (~)
let initialBits: UInt8 = 0b00001111
let invertedBits = ~initialBits  // 0b11110000
print("取反: \(String(invertedBits, radix: 2))")

/// 按位与 (&)
let firstSixBits: UInt8 = 0b11111100
let lastSixBits: UInt8 = 0b00111111
let middleFourBits = firstSixBits & lastSixBits  // 0b00111100
print("与运算: \(String(middleFourBits, radix: 2))")

/// 按位或 (|)
let someBits: UInt8 = 0b10110010
let moreBits: UInt8 = 0b01011110
let combinedbits = someBits | moreBits  // 0b11111110
print("或运算: \(String(combinedbits, radix: 2))")

/// 按位异或 (^)
let firstBits: UInt8 = 0b00010100
let otherBits: UInt8 = 0b00000101
let outputBits = firstBits ^ otherBits  // 0b00010001
print("异或运算: \(String(outputBits, radix: 2))")

// ====================
// 移位运算符 - Swift 1.0
// ====================

/// 左移 (<<)
let shiftBits: UInt8 = 4  // 0b00000100
print("左移一位: \(shiftBits << 1)")   // 8  (0b00001000)
print("左移两位: \(shiftBits << 2)")   // 16 (0b00010000)

/// 右移 (>>)
let rightShiftBits: UInt8 = 16  // 0b00010000
print("右移一位: \(rightShiftBits >> 1)")   // 8  (0b00001000)
print("右移两位: \(rightShiftBits >> 2)")   // 4  (0b00000100)

// ====================
// 溢出运算符 - Swift 1.0
// ====================
// 普通运算溢出会报错，溢出运算符允许溢出

var maxInt = Int8.max  // 127
// maxInt = maxInt + 1  // ❌ 运行时错误

/// 溢出加法 (&+)
var overflowAdd = Int8.max
overflowAdd = overflowAdd &+ 1  // -128（溢出到最小值）
print("溢出加法: \(overflowAdd)")

/// 溢出减法 (&-)
var overflowSub = Int8.min  // -128
overflowSub = overflowSub &- 1  // 127（溢出到最大值）
print("溢出减法: \(overflowSub)")

/// 溢出乘法 (&*)
var overflowMul: Int8 = 20
overflowMul = overflowMul &* 10  // 溢出
print("溢出乘法: \(overflowMul)")

// ====================
// 运算符函数 - Swift 1.0
// ====================
// 为自定义类型实现运算符

struct Vector2D {
    var x = 0.0
    var y = 0.0
}

/// 中缀运算符 - 加法
func + (left: Vector2D, right: Vector2D) -> Vector2D {
    return Vector2D(x: left.x + right.x, y: left.y + right.y)
}

let vector1 = Vector2D(x: 3.0, y: 1.0)
let vector2 = Vector2D(x: 2.0, y: 4.0)
let vectorSum = vector1 + vector2
print("向量相加: (\(vectorSum.x), \(vectorSum.y))")

/// 前缀运算符 - 取反
prefix func - (vector: Vector2D) -> Vector2D {
    return Vector2D(x: -vector.x, y: -vector.y)
}

let negativeVector = -vector1
print("向量取反: (\(negativeVector.x), \(negativeVector.y))")

/// 复合赋值运算符
func += (left: inout Vector2D, right: Vector2D) {
    left = left + right
}

var mutableVector = Vector2D(x: 1.0, y: 2.0)
mutableVector += Vector2D(x: 3.0, y: 4.0)
print("复合赋值: (\(mutableVector.x), \(mutableVector.y))")

/// 等价运算符
func == (left: Vector2D, right: Vector2D) -> Bool {
    return left.x == right.x && left.y == right.y
}

func != (left: Vector2D, right: Vector2D) -> Bool {
    return !(left == right)
}

print("向量相等: \(vector1 == vector2)")

// ====================
// 自定义运算符 - Swift 1.0
// ====================
// 定义新的运算符

/// 自定义中缀运算符
infix operator +-: AdditionPrecedence

func +- (left: Vector2D, right: Vector2D) -> Vector2D {
    return Vector2D(x: left.x + right.x, y: left.y - right.y)
}

let customResult = vector1 +- vector2
print("自定义运算符 +-: (\(customResult.x), \(customResult.y))")

/// 自定义前缀运算符
prefix operator +++

prefix func +++ (vector: Vector2D) -> Vector2D {
    return Vector2D(x: vector.x * 2, y: vector.y * 2)
}

let doubledVector = +++vector1
print("自定义前缀运算符 +++: (\(doubledVector.x), \(doubledVector.y))")

/// 自定义后缀运算符
postfix operator +++

postfix func +++ (vector: Vector2D) -> Vector2D {
    return Vector2D(x: vector.x + 1, y: vector.y + 1)
}

let incrementedVector = vector1+++
print("自定义后缀运算符 +++: (\(incrementedVector.x), \(incrementedVector.y))")

// ====================
// 运算符优先级 - Swift 1.0
// ====================
/*
 precedencegroup 定义优先级组：
 - higherThan: 比指定组优先级高
 - lowerThan: 比指定组优先级低
 - associativity: 结合性（left, right, none）
 - assignment: 是否是赋值运算符
 */

precedencegroup ExponentiationPrecedence {
    higherThan: MultiplicationPrecedence
    associativity: right
}

infix operator **: ExponentiationPrecedence

func ** (base: Double, exponent: Double) -> Double {
    return pow(base, exponent)
}

let powerResult = 2 ** 3 ** 2  // 右结合 = 2^(3^2) = 512
print("幂运算 2 ** 3 ** 2: \(powerResult)")

// ====================
// 位运算的实际应用 - Swift 1.0
// ====================

/// 使用位运算设置权限
struct Permissions: OptionSet {
    let rawValue: Int

    static let read    = Permissions(rawValue: 1 << 0)  // 001
    static let write   = Permissions(rawValue: 1 << 1)  // 010
    static let execute = Permissions(rawValue: 1 << 2)  // 100

    static let all: Permissions = [.read, .write, .execute]
}

var filePermissions: Permissions = [.read, .write]
print("有读取权限: \(filePermissions.contains(.read))")
print("有执行权限: \(filePermissions.contains(.execute))")

filePermissions.insert(.execute)
print("添加执行权限后: \(filePermissions.contains(.execute))")

filePermissions.remove(.write)
print("移除写入权限后: \(filePermissions.contains(.write))")

// ====================
// 运算符的实际应用 - Swift 1.0
// ====================

/// 范围运算符自定义
struct DateRange {
    let start: Int
    let end: Int

    func contains(_ value: Int) -> Bool {
        return value >= start && value <= end
    }
}

infix operator ...: RangeFormationPrecedence

func ... (start: Int, end: Int) -> DateRange {
    return DateRange(start: start, end: end)
}

let range = 1...10
print("5 在范围内: \(range.contains(5))")

print("\n高级运算符示例完成")
