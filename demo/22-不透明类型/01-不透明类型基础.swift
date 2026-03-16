// MARK: - 不透明类型
// 不透明类型隐藏返回值的具体类型信息

// ====================
// some 关键字 - Swift 5.1
// ====================
// 使用 some 声明返回遵循特定协议的类型，但隐藏具体类型

protocol Shape {
    func draw() -> String
}

struct Triangle: Shape {
    var size: Int

    func draw() -> String {
        var result: [String] = []
        for length in 1...size {
            result.append(String(repeating: "*", count: length))
        }
        return result.joined(separator: "\n")
    }
}

struct Square: Shape {
    var size: Int

    func draw() -> String {
        var result: [String] = []
        for _ in 1...size {
            result.append(String(repeating: "*", count: size))
        }
        return result.joined(separator: "\n")
    }
}

/// 返回不透明类型 - 返回值的具体类型被隐藏
/// 调用者只知道返回的是某个 Shape
func makeTriangle() -> some Shape {
    return Triangle(size: 3)
}

let triangle = makeTriangle()
print(triangle.draw())

// ====================
// 不透明类型 vs 协议类型 - Swift 5.1
// ====================

/// 返回协议类型 (any Shape)
/// 可以返回不同类型的 Shape
func makeShape(isTriangle: Bool) -> any Shape {
    if isTriangle {
        return Triangle(size: 3)
    } else {
        return Square(size: 3)
    }
}

/// 返回不透明类型 (some Shape)
/// 必须始终返回同一具体类型
func makeSmallTriangle() -> some Shape {
    return Triangle(size: 2)  // 始终返回 Triangle
}

// ====================
// 不透明类型的优势 - Swift 5.1
// ====================
/*
 1. 类型安全：编译器知道具体类型
 2. 性能：避免类型擦除的开销
 3. 关联类型支持：可以返回带关联类型的协议
 4. 封装：隐藏实现细节
 */

protocol Container: Equatable {
    associatedtype Item: Equatable
    var items: [Item] { get }
    func contains(_ item: Item) -> Bool
}

struct IntContainer: Container {
    var items: [Int]

    func contains(_ item: Int) -> Bool {
        return items.contains(item)
    }

    static func == (lhs: IntContainer, rhs: IntContainer) -> Bool {
        return lhs.items == rhs.items
    }
}

/// 使用不透明类型返回带关联类型的协议
func makeContainer() -> some Container {
    return IntContainer(items: [1, 2, 3, 4, 5])
}

let container = makeContainer()
print("是否包含 3: \(container.contains(3))")

// ====================
// SwiftUI 中的不透明类型 - Swift 5.1
// ====================
// SwiftUI 大量使用不透明类型

// 模拟 SwiftUI 的 View 协议
protocol View {
    associatedtype Body: View
    var body: Body { get }
}

struct Text: View {
    let content: String
    var body: some View { self }
}

struct VStack: View {
    let content: String
    var body: some View { Text(content: content) }
}

// ====================
// 多个返回类型 - Swift 5.7
// ====================
// 使用 some 可以在不同条件返回同一协议的不同类型

struct FlippedShape<T: Shape>: Shape {
    var shape: T
    func draw() -> String {
        return "翻转的: \(shape.draw())"
    }
}

struct JoinedShape<T: Shape, U: Shape>: Shape {
    var top: T
    var bottom: U
    func draw() -> String {
        return top.draw() + "\n" + bottom.draw()
    }
}

// ====================
// some 参数 - Swift 5.7
// ====================
// some 可以用于参数类型

func drawShape(_ shape: some Shape) -> String {
    return "绘制: \(shape.draw())"
}

print(drawShape(Triangle(size: 3)))

// 等价于泛型函数
func drawShapeGeneric<T: Shape>(_ shape: T) -> String {
    return "绘制: \(shape.draw())"
}

// ====================
// 实际应用示例 - Swift 5.1
// ====================

protocol Animal {
    var name: String { get }
    func speak() -> String
}

struct Dog: Animal {
    let name: String
    func speak() -> String { "汪汪！" }
}

struct Cat: Animal {
    let name: String
    func speak() -> String { "喵喵！" }
}

/// 宠物工厂 - 返回不透明类型
func createPet() -> some Animal {
    return Dog(name: "旺财")
}

let pet = createPet()
print("\(pet.name) 说: \(pet.speak())")

// ====================
// 不透明类型的限制 - Swift 5.1
// ====================
/*
 1. 函数的所有返回路径必须返回同一类型
 2. 不能用于存储属性的类型声明
 3. 不能用于类型别名
 */

// ❌ 错误示例
// func conditionalReturn(flag: Bool) -> some Shape {
//     if flag {
//         return Triangle(size: 3)  // 类型: Triangle
//     } else {
//         return Square(size: 3)    // 类型: Square - 错误！
//     }
// }

print("\n不透明类型示例完成")
