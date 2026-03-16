// MARK: - 内存安全
// Swift 的内存安全特性

// ====================
// 内存访问冲突 - Swift 4.0
// ====================
/*
 内存访问冲突发生在：
 1. 同一时间内，多个线程访问同一内存
 2. 至少有一个是写访问
 3. 访问发生重叠
 */

// ====================
// Inout 参数的冲突 - Swift 4.0
// ====================

var stepSize = 1

func increment(_ number: inout Int) {
    number += stepSize
}

// ❌ 错误：同时读写 stepSize
// increment(&stepSize)

// ✅ 正确：使用副本
func safeIncrement(_ number: inout Int, step: Int) {
    number += step
}
safeIncrement(&stepSize, step: stepSize)

// ====================
// 结构体的 mutating 方法 - Swift 4.0
// ====================

struct Balance {
    var amount: Int

    mutating func add(_ value: Int) {
        amount += value
    }
}

var balance = Balance(amount: 100)

// ✅ 安全操作
balance.add(50)

// ====================
// 值类型的访问冲突 - Swift 4.0
// ====================

struct Player {
    var health: Int
    var energy: Int

    mutating func shareHealth(with teammate: inout Player) {
        balance(&teammate.health, &health)
    }

    mutating func balance(_ a: inout Int, _ b: inout Int) {
        let temp = a
        a = b
        b = temp
    }
}

var player1 = Player(health: 100, energy: 50)
var player2 = Player(health: 80, energy: 60)

// ✅ 不同实例，安全
player1.shareHealth(with: &player2)

// ❌ 错误：同一实例的属性冲突
// player1.shareHealth(with: &player1)

// ====================
// 显式转换避免冲突 - Swift 4.0
// ====================

func safeModify(array: inout [Int]) {
    // 创建副本避免冲突
    var copy = array
    copy[0] = 100
    array = copy
}

var numbers = [1, 2, 3, 4, 5]
safeModify(array: &numbers)
print(numbers)  // [100, 2, 3, 4, 5]

// ====================
// 属性访问的线程安全 - Swift 4.0
// ====================

class ThreadSafeCounter {
    private var _value = 0
    private let lock = NSLock()

    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return _value
    }

    func increment() {
        lock.lock()
        defer { lock.unlock() }
        _value += 1
    }
}

import Foundation

let counter = ThreadSafeCounter()

// ====================
// Copy-on-Write 优化 - Swift 1.0
// ====================
// 值类型在修改时才复制

var array1 = [1, 2, 3, 4, 5]
var array2 = array1  // 此时共享存储，没有复制

array2.append(6)  // 此时才复制 array2 的存储

print("array1: \(array1)")  // [1, 2, 3, 4, 5]
print("array2: \(array2)")  // [1, 2, 3, 4, 5, 6]

// ====================
// 避免内存泄漏 - Swift 1.0
// ====================

class Resource {
    let id: Int

    init(id: Int) {
        self.id = id
        print("资源 \(id) 已创建")
    }

    deinit {
        print("资源 \(id) 已释放")
    }
}

func useResource() {
    let resource = Resource(id: 1)
    // 使用资源
    print("使用资源 \(resource.id)")
    // 函数结束时自动释放
}

useResource()

// ====================
// 安全的指针操作 - Swift 1.0
// ====================

func withUnsafePointerExample() {
    var value = 10

    // 安全地使用指针
    withUnsafePointer(to: &value) { pointer in
        print("值: \(pointer.pointee)")
    }

    // 安全地使用可变指针
    withUnsafeMutablePointer(to: &value) { pointer in
        pointer.pointee = 20
    }

    print("修改后的值: \(value)")
}

withUnsafePointerExample()

// ====================
// 内存安全的最佳实践 - Swift 1.0
// ====================
/*
 1. 使用值类型避免共享状态
 2. 使用 weak/unowned 避免循环引用
 3. 避免同时读写同一变量
 4. 使用 defer 确保资源释放
 5. 优先使用 Swift 提供的安全 API
 */

// defer 确保资源释放
func processFile() {
    print("打开文件")

    defer {
        print("关闭文件")  // 无论如何都会执行
    }

    print("处理文件内容")

    // 可能提前返回
    if true {
        return
    }

    print("更多处理")
}

processFile()

print("\n内存安全示例完成")
