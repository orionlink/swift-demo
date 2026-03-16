// MARK: - 数值字面量
// Swift 支持多种数值字面量格式

// ====================
// 整数字面量 - Swift 1.0
// ====================
let decimalInteger = 17           // 十进制
let binaryInteger = 0b10001       // 二进制 (17)
let octalInteger = 0o21           // 八进制 (17)
let hexadecimalInteger = 0x11     // 十六进制 (17)

// ====================
// 浮点字面量 - Swift 1.0
// ====================
let decimalDouble = 12.1875       // 十进制
let exponentDouble = 1.21875e1    // 十进制指数 (12.1875)
let hexadecimalDouble = 0xF.3p0   // 十六进制指数 (15.1875)

// 指数说明：
// e 表示 × 10^n (十进制)
// p 表示 × 2^n (十六进制)

// 示例
let exp1 = 1.25e2    // 1.25 × 10² = 125.0
let exp2 = 1.25e-2   // 1.25 × 10⁻² = 0.0125
let exp3 = 0xFp2     // 15 × 2² = 60.0
let exp4 = 0xFp-2    // 15 × 2⁻² = 3.75

// ====================
// 数值下划线分隔 - Swift 1.0
// ====================
// 使用下划线提高可读性
let paddedDouble = 000123.456
let oneMillion = 1_000_000
let justOverOneMillion = 1_000_000.000_000_1
print("paddedDouble: \(paddedDouble)")
print("oneMillion: \(oneMillion)")
print("justOverOneMillion: \(justOverOneMillion)")

// 下划线可以放在任意位置（除了开头）
let million = 1_0_0_0_0_0_0  // 有效但不推荐

// ====================
// 整数边界 - Swift 1.0
// ====================
// 访问整数类型的边界
print("Int8 range: \(Int8.min) to \(Int8.max)")        // -128 to 127
print("UInt8 range: \(UInt8.min) to \(UInt8.max)")     // 0 to 255
print("Int32 range: \(Int32.min) to \(Int32.max)")
print("Int64 range: \(Int64.min) to \(Int64.max)")

// ====================
// 128 位整数字面量 - Swift 6.0
// ====================
// Swift 6.0 支持 Int128/UInt128 字面量
let int128Value: Int128 = 170141183460469231731687303715884105727
let uint128Value: UInt128 = 340282366920938463463374607431768211455

// 使用十六进制表示更大的数
let hex128: UInt128 = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF

// ====================
// 数值类型推断优先级 - Swift 1.0
// ====================
// 整数字面量默认推断为 Int
let inferredInt = 42  // Int

// 浮点字面量默认推断为 Double
let inferredDouble = 3.14  // Double

// 表达式中有浮点数，结果为 Double
let mixed = 3 + 0.14  // Double

// 显式指定 Float
let explicitFloat: Float = 3.14

// ====================
// 科学计数法 - Swift 1.0
// ====================
let avogadro = 6.022e23    // 阿伏伽德罗常数
let planck = 6.626e-34     // 普朗克常数
let lightSpeed = 2.998e8   // 光速 (m/s)

// ====================
// 进制转换示例 - Swift 1.0
// ====================
// 验证不同进制表示同一个数
let value = 255
print("十进制: \(value)")
print("二进制: \(String(value, radix: 2))")      // 11111111
print("八进制: \(String(value, radix: 8))")      // 377
print("十六进制: \(String(value, radix: 16))")   // ff

// 使用初始化器从字符串解析不同进制
let fromBinary = Int("11111111", radix: 2)!    // 255
let fromOctal = Int("377", radix: 8)!          // 255
let fromHex = Int("ff", radix: 16)!            // 255
