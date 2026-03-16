// MARK: - 结构体 vs 类
// 选择使用结构体还是类的指导原则

// ====================
// 值类型 vs 引用类型
// ====================

// 结构体：值类型（复制）
struct PointStruct {
    var x: Double
    var y: Double
}

var pointA = PointStruct(x: 1, y: 2)
var pointB = pointA  // 完整复制
pointB.x = 10
print("pointA.x = \(pointA.x)")  // 1（未改变）
print("pointB.x = \(pointB.x)")  // 10

// 类：引用类型（共享）
class PointClass {
    var x: Double
    var y: Double
    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

var pointC = PointClass(x: 1, y: 2)
var pointD = pointC  // 共享引用
pointD.x = 10
print("pointC.x = \(pointC.x)")  // 10（改变了！）
print("pointD.x = \(pointD.x)")  // 10

// ====================
// 何时使用结构体 - Swift 1.0
// ====================
/*
 推荐使用结构体的情况：
 1. 主要目的是封装少量简单的数据值
 2. 在赋值或传递时，期望值被复制而不是引用
 3. 存储的属性本身是值类型
 4. 不需要继承
 */

// 示例：几何形状
struct Size {
    var width: Double
    var height: Double
}

struct Point {
    var x: Double
    var y: Double
}

struct Rect {
    var origin: Point
    var size: Size

    var area: Double {
        return size.width * size.height
    }
}

// 示例：坐标
struct Coordinate {
    let latitude: Double
    let longitude: Double
}

// 示例：范围
struct Range {
    var start: Int
    var end: Int
}

// ====================
// 何时使用类 - Swift 1.0
// ====================
/*
 推荐使用类的情况：
 1. 需要继承
 2. 需要引用语义（多个地方共享同一个实例）
 3. 需要析构器（deinit）释放资源
 4. 需要引用计数管理
 */

// 示例：视图层次结构（需要继承）
class View {
    var subviews: [View] = []
    var superview: View?

    func addSubview(_ view: View) {
        subviews.append(view)
        view.superview = self
    }
}

// 示例：网络管理器（需要共享实例）
class NetworkManager {
    static let shared = NetworkManager()
    private init() {}

    var sessionToken: String?

    func request(url: String) {
        // 使用 sessionToken
    }
}

// 示例：资源管理（需要析构器）
class FileHandle {
    let path: String
    var handle: Int?

    init(path: String) {
        self.path = path
        // 打开文件
        handle = 1
    }

    deinit {
        // 关闭文件
        handle = nil
        print("File closed")
    }
}

// ====================
// Swift 5.6+: 遵循协议的结构体 - SE-0346
// ====================
// 结构体可以实现大部分协议，包括 Equatable, Hashable, Codable
struct User: Equatable, Hashable, Codable {
    let id: Int
    var name: String
    var email: String
}

let user1 = User(id: 1, name: "Alice", email: "alice@example.com")
let user2 = User(id: 1, name: "Alice", email: "alice@example.com")
print(user1 == user2)  // true

// ====================
// String 和 Array 是值类型 - Swift 1.0
// ====================
// Swift 中 String, Array, Dictionary, Set 都是值类型
// 这意味着它们在传递时会被复制

var string1 = "Hello"
var string2 = string1
string2 += " World"
print(string1)  // "Hello"（未改变）
print(string2)  // "Hello World"

var array1 = [1, 2, 3]
var array2 = array1
array2.append(4)
print(array1)  // [1, 2, 3]（未改变）
print(array2)  // [1, 2, 3, 4]

// ====================
// 写时复制 (Copy-on-Write) - Swift 1.0
// ====================
// Swift 标准库使用写时复制优化性能
// 只有在实际修改时才创建副本

var bigArray = [Int](repeating: 0, count: 1_000_000)
var bigArrayCopy = bigArray  // 不立即复制，共享存储

print("Before modification: same storage")
bigArrayCopy[0] = 1  // 此时才创建副本
print("After modification: different storage")

// ====================
// 结构体的 mutating - Swift 1.0
// ====================
// 结构体的方法如果修改属性，必须标记为 mutating
struct Counter {
    var count = 0

    mutating func increment() {
        count += 1
    }
}

var counter = Counter()
counter.increment()

// 类不需要 mutating，因为它是引用类型
class CounterClass {
    var count = 0

    func increment() {
        count += 1
    }
}

// ====================
// 结构体与闭包 - Swift 1.0
// ====================
// 结构体中的闭包捕获 self 需要注意
struct ViewModel {
    var data: String

    // 延迟属性使用闭包
    lazy var description: String = {
        // 这里捕获的是值副本（如果用 [data]）
        return "Data: \(self.data)"
    }()
}

// ====================
// 性能考虑 - Swift 1.0
// ====================
/*
 结构体：
 - 通常分配在栈上（更快）
 - 没有引用计数的开销
 - 适合小型数据

 类：
 - 分配在堆上
 - 有引用计数开销
 - 适合复杂对象和需要共享的场景
 */

// 使用 inout 避免不必要的复制
func modifyPoint(_ point: inout Point) {
    point.x += 1
    point.y += 1
}

var myPoint = Point(x: 1, y: 1)
modifyPoint(&myPoint)
print("(\(myPoint.x), \(myPoint.y))")  // (2.0, 2.0)
