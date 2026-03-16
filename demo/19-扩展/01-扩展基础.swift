// MARK: - 扩展
// 扩展为现有的类、结构体、枚举或协议添加新功能

// ====================
// 扩展基础 - Swift 1.0
// ====================
// 使用 extension 关键字定义扩展

/// 扩展 Double 类型
extension Double {
    /// 计算平方
    var squared: Double {
        return self * self
    }

    /// 计算立方
    var cubed: Double {
        return self * self * self
    }

    /// 转换为绝对值
    var absolute: Double {
        return self >= 0 ? self : -self
    }
}

let number: Double = -5.0
print("\(number) 的平方: \(number.squared)")  // 25.0
print("\(number) 的绝对值: \(number.absolute)")  // 5.0

// ====================
// 计算属性扩展 - Swift 1.0
// ====================
// 扩展可以添加计算属性，但不能添加存储属性

extension Int {
    /// 是否为偶数
    var isEven: Bool {
        return self % 2 == 0
    }

    /// 是否为奇数
    var isOdd: Bool {
        return self % 2 != 0
    }

    /// 转换为 Double
    var toDouble: Double {
        return Double(self)
    }
}

print("4 是偶数: \(4.isEven)")  // true
print("7 是奇数: \(7.isOdd)")  // true

// ====================
// 方法扩展 - Swift 1.0
// ====================
// 扩展可以添加实例方法和类型方法

extension String {
    /// 重复字符串
    func repeated(_ times: Int) -> String {
        var result = ""
        for _ in 0..<times {
            result += self
        }
        return result
    }

    /// 是否为空或只有空白
    var isBlank: Bool {
        return self.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// 首字母大写
    var capitalized: String {
        guard !isEmpty else { return self }
        return prefix(1).uppercased() + dropFirst()
    }
}

print("Hello".repeated(3))  // HelloHelloHello
print("  ".isBlank)  // true

// ====================
// 可变实例方法 - Swift 1.0
// ====================
// 使用 mutating 修改实例本身

extension Array {
    /// 随机打乱数组（原地修改）
    mutating func shuffleInPlace() {
        for i in 0..<count {
            let j = Int.random(in: 0..<count)
            swapAt(i, j)
        }
    }

    /// 随机取出一个元素
    var randomElement: Element? {
        return isEmpty ? nil : self[Int.random(in: 0..<count)]
    }
}

var numbers = [1, 2, 3, 4, 5]
numbers.shuffleInPlace()
print("随机元素: \(numbers.randomElement ?? 0)")

// ====================
// 构造器扩展 - Swift 1.0
// ====================
// 扩展可以添加新的构造器

struct Size {
    var width = 0.0
    var height = 0.0
}

extension Size {
    /// 使用正方形边长初始化
    init(square side: Double) {
        self.init(width: side, height: side)
    }

    /// 使用面积初始化
    init(area: Double) {
        let side = area.squareRoot()
        self.init(square: side)
    }
}

let square = Size(square: 10)
let areaSize = Size(area: 100)
print("正方形尺寸: \(square.width) x \(square.height)")

// ====================
// 下标扩展 - Swift 1.0
// ====================
// 扩展可以添加新的下标

extension Array {
    /// 安全下标，防止越界
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

let array = [1, 2, 3, 4, 5]
print("安全访问索引 10: \(array[safe: 10] ?? 0)")  // 0（不会崩溃）

// ====================
// 嵌套类型扩展 - Swift 1.0
// ====================
// 扩展可以添加新的嵌套类型

extension Int {
    /// 数字分类
    enum Category {
        case small, medium, large
    }

    /// 获取数字分类
    var category: Category {
        switch self {
        case 0..<10: return .small
        case 10..<100: return .medium
        default: return .large
        }
    }
}

print("50 的分类: \(50.category)")  // medium

// ====================
// 协议扩展 - Swift 2.0
// ====================
// 扩展可以为协议提供默认实现

protocol TextRepresentable {
    var textDescription: String { get }
}

extension TextRepresentable {
    var textDescription: String {
        return "默认描述"
    }
}

struct Document: TextRepresentable {
    var title: String
    // 不实现 textDescription，使用默认值
}

let doc = Document(title: "Swift 教程")
print(doc.textDescription)  // 默认描述

// ====================
// 扩展的实际应用 - Swift 1.0
// ====================

/// 扩展 Array，添加便捷方法
extension Array where Element: Numeric {
    /// 求和
    var sum: Element {
        return reduce(0, +)
    }
}

let scores = [85, 90, 78, 92, 88]
print("总分: \(scores.sum)")

/// 扩展 Collection
extension Collection {
    /// 是否只有一个元素
    var hasExactlyOneElement: Bool {
        return count == 1
    }
}

print("[1] 只有一个元素: \([1].hasExactlyOneElement)")  // true

print("\n扩展示例完成")
