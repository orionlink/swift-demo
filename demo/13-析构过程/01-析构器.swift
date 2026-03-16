// MARK: - 析构过程
// 析构器在实例被释放前调用，用于清理资源

// ====================
// 析构器基础 - Swift 1.0
// ====================
// 使用 deinit 定义析构器（仅适用于类）

class Bank {
    /// 银行中的硬币数量
    static var coinsInBank = 10_000

    /// 分发硬币
    static func distribute(coins numberOfCoinsRequested: Int) -> Int {
        let numberOfCoinsToVend = min(numberOfCoinsRequested, coinsInBank)
        coinsInBank -= numberOfCoinsToVend
        return numberOfCoinsToVend
    }

    /// 收回硬币
    static func receive(coins: Int) {
        coinsInBank += coins
    }
}

class Player {
    var coinsInPurse: Int

    init(coins: Int) {
        coinsInPurse = Bank.distribute(coins: coins)
    }

    /// 析构器 - 在实例被释放前调用
    deinit {
        print("玩家正在离开游戏")
        Bank.receive(coins: coinsInPurse)
        print("已归还 \(coinsInPurse) 个硬币给银行")
    }
}

// 创建玩家
var playerOne: Player? = Player(coins: 100)
print("玩家有 \(playerOne!.coinsInPurse) 个硬币")
print("银行有 \(Bank.coinsInBank) 个硬币")

// 释放玩家（将引用设为 nil）
playerOne = nil
// 析构器被调用，硬币归还给银行
print("银行现在有 \(Bank.coinsInBank) 个硬币")

// ====================
// 析构器的实际应用 - Swift 1.0
// ====================

/// 文件处理器 - 演示资源清理
class FileHandler {
    let filename: String
    private var isOpen = false

    init(filename: String) {
        self.filename = filename
        isOpen = true
        print("打开文件: \(filename)")
    }

    func readData() -> String {
        guard isOpen else {
            return "文件未打开"
        }
        return "这是 \(filename) 的内容"
    }

    /// 析构器 - 确保文件被关闭
    deinit {
        if isOpen {
            print("关闭文件: \(filename)")
            isOpen = false
        }
    }
}

do {
    let handler = FileHandler(filename: "data.txt")
    print(handler.readData())
    // handler 在此处离开作用域，析构器被调用
}
print("--- 作用域结束 ---\n")

// ====================
// 多个实例的析构顺序 - Swift 1.0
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

func createResources() {
    let r1 = Resource(id: 1)
    let r2 = Resource(id: 2)
    let r3 = Resource(id: 3)
    print("函数即将返回")
    // 析构顺序：后创建的先释放
}

createResources()
print("--- 函数返回后 ---\n")

// ====================
// 网络连接管理器 - Swift 1.0
// ====================

class NetworkConnection {
    let serverAddress: String
    private var connected = false

    init(serverAddress: String) {
        self.serverAddress = serverAddress
        // 模拟连接
        print("正在连接服务器: \(serverAddress)")
        connected = true
        print("已连接")
    }

    func sendData(_ data: String) {
        guard connected else {
            print("未连接，无法发送数据")
            return
        }
        print("发送数据到 \(serverAddress): \(data)")
    }

    func receiveData() -> String? {
        guard connected else {
            print("未连接，无法接收数据")
            return nil
        }
        return "来自 \(serverAddress) 的响应"
    }

    deinit {
        if connected {
            print("断开与服务器的连接: \(serverAddress)")
            connected = false
        }
    }
}

var connection: NetworkConnection? = NetworkConnection(serverAddress: "api.example.com")
connection?.sendData("Hello")
connection = nil  // 断开连接

// ====================
// 缓存管理器 - Swift 1.0
// ====================

class CacheManager {
    static var totalCaches = 0

    private var cache: [String: Any] = [:]
    let name: String

    init(name: String) {
        self.name = name
        CacheManager.totalCaches += 1
        print("缓存 '\(name)' 已创建（总数: \(CacheManager.totalCaches)）")
    }

    func set(_ value: Any, forKey key: String) {
        cache[key] = value
    }

    func get(_ key: String) -> Any? {
        return cache[key]
    }

    func clear() {
        cache.removeAll()
        print("缓存 '\(name)' 已清空")
    }

    deinit {
        CacheManager.totalCaches -= 1
        print("缓存 '\(name)' 已释放（剩余: \(CacheManager.totalCaches)）")
    }
}

var cache1: CacheManager? = CacheManager(name: "用户数据")
var cache2: CacheManager? = CacheManager(name: "图片缓存")

cache1?.set("张三", forKey: "name")
cache1 = nil  // 释放缓存1

print("\n剩余缓存数: \(CacheManager.totalCaches)")
cache2 = nil  // 释放缓存2

// ====================
// 析构器与循环引用 - Swift 1.0
// ====================
// 注意：循环引用会导致析构器不被调用

class Node {
    let value: Int
    var next: Node?  // 强引用

    init(value: Int) {
        self.value = value
        print("节点 \(value) 已创建")
    }

    deinit {
        print("节点 \(value) 已释放")
    }
}

// 创建链表（无循环引用）
var node1: Node? = Node(value: 1)
var node2: Node? = Node(value: 2)

node1?.next = node2
// 此时 node1 和 node2 都可以被正常释放

node1 = nil  // 释放节点1
node2 = nil  // 释放节点2

print("\n--- 析构器示例结束 ---")
