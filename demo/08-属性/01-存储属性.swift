// MARK: - 存储属性
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 存储属性                                    │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 存储属性是存储在实例中的常量(let)或变量(var)               │
 │ 2. 可以有默认值，也可以在初始化器中设置                       │
 │ 3. lazy var 实现延迟加载                                     │
 │                                                             │
 │ ⭐️ 存储属性 vs 计算属性：                                    │
 │ - 存储属性：直接存储值，占用内存                             │
 │ - 计算属性：通过 getter/setter 计算，不占用额外内存           │
 │                                                             │
 │ ⚠️ 重要规则：                                                │
 │ - 值类型（struct/enum）的 let 实例，所有属性都不可变          │
 │ - 引用类型（class）的 let 实例，var 属性仍可修改              │
 │ - lazy 属性必须是 var                                        │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 存储属性基础 - Swift 1.0
// ====================
/*
 💡 核心概念：存储属性直接存储数据
 - var：可变存储属性
 - let：常量存储属性（初始化后不可修改）
 
 ⚠️ 注意：
 - 存储属性必须在初始化完成前有值
 - 可以在声明时提供默认值
 - 可以在初始化器中设置初始值
 */
struct FixedLengthRange {
    /// 可变存储属性 - 范围的第一个值
    var firstValue: Int
    /// 常量存储属性 - 范围的长度（不可修改）
    let length: Int
}

// 创建实例
var rangeOfThreeItems = FixedLengthRange(firstValue: 0, length: 3)
// rangeOfThreeItems 表示整数 0, 1, 2

// 修改可变属性
rangeOfThreeItems.firstValue = 6
// rangeOfThreeItems 现在表示整数 6, 7, 8

// 注意：length 是常量属性，创建后不能修改
// rangeOfThreeItems.length = 4  // ❌ 编译错误

// ====================
// 常量结构体实例的存储属性 - Swift 1.0
// ====================
/*
 💡 核心概念：值类型的不可变性
 - 结构体实例声明为 let 时，所有属性都变为不可变
 - 即使属性声明为 var，也无法修改
 - 这是因为值类型是整体复制的，常量意味着整个值不可变
 
 ⚠️ 与类的区别：
 - 类实例声明为 let 时，var 属性仍可修改
 - 因为类是引用类型，let 只限制引用本身
 */
let rangeOfFourItems = FixedLengthRange(firstValue: 0, length: 4)
// rangeOfFourItems 表示整数 0, 1, 2, 3

// 即使 firstValue 是 var，也无法修改
// rangeOfFourItems.firstValue = 6  // ❌ 编译错误
// 因为整个结构体是常量，所以所有属性都不可变

// ====================
// 延迟存储属性 (lazy var) - Swift 1.0
// ====================
/*
 💡 核心概念：延迟初始化
 - lazy var：只有首次访问时才初始化
 - 适用于初始化开销大或依赖外部因素的场景
 - 必须是 var（因为初始值可能在初始化后才设置）
 
 ⚠️ 注意事项：
 - lazy 属性不是原子操作的，多线程环境下需要额外同步
 - 如果在初始化完成前被多线程访问，可能被初始化多次
 - 使用闭包初始化时，闭包会捕获 self（注意循环引用）
 
 📝 使用场景：
 - 加载大型资源（图片、数据库连接）
 - 需要复杂计算的属性
 - 依赖其他属性或外部状态的初始化
 */

/// 数据导入器类 - 模拟耗时的数据加载操作
class DataImporter {
    /// 文件名
    var filename = "data.txt"

    /// 初始化器 - 模拟耗时的导入过程
    init() {
        // 这里模拟耗时的数据导入操作
        print("DataImporter: 正在导入数据...")
    }

    /// 导入的数据
    var importedData: [String] = ["数据1", "数据2", "数据3"]
}

/// 数据管理器 - 使用延迟加载优化性能
class DataManager {
    /// 延迟加载的导入器
    /// 只有在首次访问 importer 属性时才会创建 DataImporter 实例
    /// 这样可以避免不必要的初始化开销
    lazy var importer = DataImporter()

    /// 已处理的数据
    var data: [String] = []

    /// 添加数据
    func addData(_ item: String) {
        data.append(item)
    }
}

// 创建 DataManager 实例
// 此时 importer 还未创建，不会打印 "正在导入数据..."
let manager = DataManager()
manager.addData("一些数据")
print("DataManager 已创建，importer 尚未初始化")

// 首次访问 importer 时才会创建
// 此时才会打印 "正在导入数据..."
print("首次访问 importer: \(manager.importer.importedData)")

// 再次访问不会重新创建（lazy 只初始化一次）
print("再次访问 importer: \(manager.importer.importedData)")

// ====================
// 延迟属性的实际应用场景 - Swift 1.0
// ====================
/*
 💡 核心概念：使用闭包初始化 lazy 属性
 - 闭包在首次访问时执行
 - () 表示立即执行闭包并将结果赋值
 - 闭包内可以访问 self（此时 self 已初始化完成）
 
 ⚠️ 注意循环引用：
 - 闭包会捕获 self
 - 如果闭包中使用 self，需要考虑是否使用 [unowned self] 或 [weak self]
 - 通常 lazy 属性不会造成循环引用（因为 self 持有闭包，但闭包不持有 self）
 */

/// 用户配置类 - 使用延迟加载优化启动性能
class UserSettings {
    /// 用户名
    var username: String

    /// 延迟加载的复杂配置
    /// 只有在需要时才会加载完整的配置信息
    /// ⚠️ 注意：() 表示立即执行闭包
    lazy var advancedConfig: [String: Any] = {
        print("加载高级配置...")
        // 模拟从文件或网络加载配置
        // 这里可以使用 self（因为 lazy 确保此时 self 已初始化）
        return [
            "theme": "dark",
            "language": "zh-CN",
            "notifications": true,
            "autoSave": true,
            "fontSize": 14,
            "username": self.username  // 可以访问 self
        ]
    }()  // () 意味着：定义后立即调用闭包，将返回值赋给属性

    init(username: String) {
        self.username = username
        print("UserSettings 初始化完成")
    }
}

// 创建用户设置
let settings = UserSettings(username: "张三")
// 此时 advancedConfig 还未加载

// 只有访问时才加载
print("主题: \(settings.advancedConfig["theme"] ?? "default")")

// ====================
// 存储属性和实例变量 - Swift 1.0
// ====================
/*
 💡 核心概念：Swift 统一了属性和实例变量
 - Objective-C：属性和实例变量（ivar）是分开的
 - Swift：只有属性，没有单独的实例变量
 - 属性就是存储数据的唯一方式
 
 ⚠️ 优点：
 - 简化代码，减少概念
 - 统一的访问语法
 - 自动内存管理
 */

// ====================
// 值类型 vs 引用类型的不可变性 - Swift 1.0
// ====================
/*
 💡 核心概念：let 对不同类型的影响不同
 
 ┌───────────────────┬──────────────────────────────────────┐
 │      类型         │         let 的影响                   │
 ├───────────────────┼──────────────────────────────────────┤
 │  值类型（struct） │  所有属性都不可变，整体不可变          │
 │  引用类型（class）│  引用不可变，但 var 属性仍可修改       │
 └───────────────────┴──────────────────────────────────────┘
 
 ⚠️ 重要：
 - 这是值类型和引用类型的核心区别之一
 - 设计时需要考虑这种差异
 */

struct Point {
    var x: Double
    var y: Double
}

class PointClass {
    var x: Double
    var y: Double

    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

// 值类型常量
let constantPoint = Point(x: 1, y: 2)
// constantPoint.x = 3  // ❌ 编译错误：所有属性都不可变

// 引用类型常量
let constantPointClass = PointClass(x: 1, y: 2)
constantPointClass.x = 3  // ✅ 可以修改（类的属性仍可变）
// constantPointClass = PointClass(x: 0, y: 0)  // ❌ 不能修改引用本身

// ====================
// 属性初始值 - Swift 1.0
// ====================
/*
 💡 核心概念：存储属性必须有初始值
 - 在声明时提供默认值
 - 或在初始化器中设置
 - 可选类型属性自动初始化为 nil
 
 ⚠️ 两段式初始化：
 1. 第一阶段：所有存储属性都必须有初始值
 2. 第二阶段：可以修改属性和访问 self
 */
struct Rectangle {
    /// 宽度 - 声明时提供默认值
    var width: Double = 0.0
    /// 高度 - 声明时提供默认值
    var height: Double = 0.0

    /// 计算面积（计算属性，不存储值）
    var area: Double {
        return width * height
    }
}

// 使用默认值创建
var rect = Rectangle()
print("面积: \(rect.area)")  // 0.0

// 使用自定义值创建（成员初始化器）
rect = Rectangle(width: 10, height: 20)
print("面积: \(rect.area)")  // 200.0

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 存储属性直接存储数据，占用内存                             │
 │ ✅ var 属性可变，let 属性不可变                               │
 │ ✅ lazy var 延迟初始化，首次访问时才创建                      │
 │ ✅ 值类型的 let 实例，所有属性都不可变                        │
 │ ✅ 引用类型的 let 实例，var 属性仍可修改                      │
 │ ✅ 存储属性必须在初始化完成前有值                             │
 │                                                             │
 │ 🔍 lazy 使用场景：                                           │
 │   - 初始化开销大的属性                                       │
 │   - 依赖其他属性或外部状态                                   │
 │   - 可能不会被使用的属性                                     │
 └─────────────────────────────────────────────────────────────┘
 */
