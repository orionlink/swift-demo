// MARK: - 闭包高级特性
// 闭包的更多用法和技巧

// ====================
// 闭包捕获列表 - Swift 1.0
// ====================
// 显式指定捕获的值
func captureListExample() {
    var a = 0
    var b = 0
    let closure = { [a] in
        // a 是值捕获（创建副本）
        // b 是引用捕获
        print("a: \(a), b: \(b)")
    }
    a = 10
    b = 10
    closure()  // "a: 0, b: 10"
}

// ====================
// 循环引用与弱引用 - Swift 1.0
// ====================
class HTMLElement {
    let name: String
    let text: String?

    // 使用 [unowned self] 避免循环引用
    lazy var asHTML: () -> String = { [unowned self] in
        if let text = self.text {
            return "<\(self.name)>\(text)</\(self.name)>"
        } else {
            return "<\(self.name) />"
        }
    }

    init(name: String, text: String? = nil) {
        self.name = name
        self.text = text
    }

    deinit {
        print("\(name) is being deinitialized")
    }
}

var heading: HTMLElement? = HTMLElement(name: "h1", text: "some text")
print(heading!.asHTML())  // "<h1>some text</h1>"
heading = nil  // "h1 is being deinitialized"

// weak vs unowned
// weak: 捕获的引用可能变为 nil，类型是 Optional
// unowned: 捕获的引用不会变为 nil，访问时必须是有效的

// weak 示例
class Owner {
    var name: String
    var closure: (() -> Void)?

    init(name: String) {
        self.name = name
    }

    func setupClosure() {
        // [weak self] 因为 self 可能先于闭包被释放
        closure = { [weak self] in
            guard let self = self else {
                print("Owner is gone")
                return
            }
            print("Owner name: \(self.name)")
        }
    }

    deinit {
        print("Owner deinit")
    }
}

// ====================
// 多尾随闭包 - Swift 5.3
// ====================
// 当函数有多个闭包参数时，可以使用多尾随闭包语法
func loadPicture(from server: String,
                 completion: (String) -> Void,
                 onFailure: () -> Void) {
    // 模拟加载
    if server.isEmpty {
        onFailure()
    } else {
        completion("Picture from \(server)")
    }
}

// 传统写法
loadPicture(from: "server.com", completion: { picture in
    print(picture)
}, onFailure: {
    print("Failed to load")
})

// 多尾随闭包语法 - Swift 5.3
loadPicture(from: "server.com") { picture in
    print(picture)
} onFailure: {
    print("Failed to load")
}

// ====================
// 闭包作为属性 - Swift 1.0
// ====================
struct Button {
    var title: String
    var action: () -> Void

    func click() {
        action()
    }
}

let button = Button(title: "Submit") {
    print("Button clicked!")
}
button.click()

// lazy 闭包属性
class ViewModel {
    lazy var loadData: () -> Void = { [weak self] in
        print("Loading data...")
        self?.processData()
    }

    func processData() {
        print("Processing data")
    }
}

// ====================
// 闭包作为计算属性 - Swift 1.0
// ====================
struct Calculator {
    var a: Int
    var b: Int

    // 计算属性使用闭包逻辑
    var sum: Int {
        return a + b
    }

    // 使用立即执行的闭包初始化
    let description: String = {
        return "A calculator"
    }()
}

// ====================
// 闭包的内存管理 - Swift 1.0
// ====================
// 闭包是引用类型，需要小心循环引用

typealias Data = [UInt8]  // 简化示例

class NetworkManager {
    var onRequestComplete: ((Data) -> Void)?

    func fetchData() {
        // 错误：会造成循环引用
        // onRequestComplete = { data in
        //     self.process(data)  // 强引用 self
        // }

        // 正确：使用 [weak self]
        onRequestComplete = { [weak self] data in
            self?.process(data)
        }
    }

    func process(_ data: Data) {
        print("Processing data: \(data.count) bytes")
    }
}

// ====================
// 闭包表达式作为下标 - Swift 4.0
// ====================
struct CustomCollection {
    var items: [Int]

    subscript(predicate: (Int) -> Bool) -> [Int] {
        return items.filter(predicate)
    }
}

let collection = CustomCollection(items: [1, 2, 3, 4, 5, 6])
let evenItems = collection[{ $0 % 2 == 0 }]
print(evenItems)  // [2, 4, 6]

// ====================
// 结果构建器中的闭包 - Swift 5.4
// ====================
@resultBuilder
struct StringBuilder {
    static func buildBlock(_ components: String...) -> String {
        return components.joined()
    }
}

func buildString(@StringBuilder _ content: () -> String) -> String {
    return content()
}

let message = buildString {
    "Hello, "
    "World!"
}
print(message)  // "Hello, World!"

// ====================
// 闭包和并发 - Swift 5.5
// ====================
// @Sendable 闭包：可以安全跨并发域传递
let sendableClosure: @Sendable (Int) -> Int = { x in
    return x * 2
}

// Task 中使用闭包
Task {
    let result = await withCheckedContinuation { continuation in
        // 异步操作
        continuation.resume(returning: 42)
    }
    print(result)
}
