// MARK: - 访问控制
// 访问控制用于限制代码其他部分的访问级别

// ====================
// 访问级别 - Swift 1.0
// ====================
/*
 Swift 的访问级别（从高到低）：
 1. open        - 最开放，仅限类，可被其他模块继承和重写
 2. public      - 可被其他模块访问，但不能继承/重写
 3. internal    - 默认级别，仅限本模块内访问
 4. fileprivate - 仅限本文件内访问
 5. private     - 仅限本作用域内访问
 */

// ====================
// private 访问级别 - Swift 1.0
// ====================
// 只能在定义的作用域内访问

struct PrivateExample {
    /// 私有属性
    private var secretValue: Int = 42

    /// 公开方法访问私有属性
    func getSecret() -> Int {
        return secretValue
    }

    /// 私有方法
    private func secretMethod() {
        print("这是私有方法")
    }
}

let privateEx = PrivateExample()
print("私有值: \(privateEx.getSecret())")
// privateEx.secretValue  // ❌ 错误：私有属性无法访问
// privateEx.secretMethod()  // ❌ 错误：私有方法无法访问

// ====================
// fileprivate 访问级别 - Swift 3.0
// ====================
// 同一源文件内可访问

struct FilePrivateExample {
    /// 文件私有属性
    fileprivate var filePrivateValue: String = "文件内可见"
}

let filePrivateEx = FilePrivateExample()
// 在同一文件内可以访问
print("文件私有值: \(filePrivateEx.filePrivateValue)")

// ====================
// internal 访问级别 - Swift 1.0
// ====================
// 默认级别，模块内可访问（不写访问修饰符就是 internal）

struct InternalExample {
    /// 内部属性（默认）
    var internalValue: String = "模块内可见"

    /// 显式声明 internal
    internal var explicitInternal: String = "也是模块内可见"
}

// ====================
// public 访问级别 - Swift 1.0
// ====================
// 可被其他模块访问

/// 公开类
public class PublicClass {
    /// 公开属性
    public var publicProperty: String = "公开可见"

    /// 公开方法
    public func publicMethod() {
        print("公开方法")
    }

    /// 内部属性（即使类是公开的）
    var internalProperty: String = "模块内可见"
}

// ====================
// open 访问级别 - Swift 3.0
// ====================
// 仅用于类，可被其他模块继承和重写

/// 开放类 - 可被继承
open class OpenClass {
    /// 开放方法 - 可被重写
    open func openMethod() {
        print("开放方法，可被重写")
    }

    /// 公开方法 - 不能被其他模块重写
    public func publicMethod() {
        print("公开方法，不能被其他模块重写")
    }
}

/// 子类化开放类
class SubclassOfOpen: OpenClass {
    override func openMethod() {
        print("重写的开放方法")
    }

    // override func publicMethod() { }  // ❌ 同模块内可以，跨模块不行
}

// ====================
// 构造器的访问级别 - Swift 1.0
// ====================

class AccessControlExample {
    var name: String

    /// 公开构造器
    public init(name: String) {
        self.name = name
    }

    /// 私有构造器（单例模式常用）
    private init() {
        self.name = "默认名称"
    }

    /// 静态共享实例
    static let shared = AccessControlExample()
}

let example1 = AccessControlExample(name: "张三")
let example2 = AccessControlExample.shared
// let example3 = AccessControlExample()  // ❌ 私有构造器

// ====================
// 属性的访问级别 - Swift 1.0
// ====================

struct PropertyAccess {
    /// 公开读取，私有设置
    public private(set) var readOnlyProperty: Int

    /// 文件内读取，私有设置
    fileprivate private(set) var fileReadOnly: String

    init(readOnly: Int, fileReadOnly: String) {
        self.readOnlyProperty = readOnly
        self.fileReadOnly = fileReadOnly
    }

    mutating func updateValue(_ newValue: Int) {
        readOnlyProperty = newValue  // 内部可以设置
    }
}

var propAccess = PropertyAccess(readOnly: 100, fileReadOnly: "test")
print("只读属性: \(propAccess.readOnlyProperty)")
// propAccess.readOnlyProperty = 200  // ❌ 无法设置
propAccess.updateValue(200)  // ✅ 通过方法设置

// ====================
// 扩展的访问级别 - Swift 1.0
// ====================

struct ExtendedStruct {
    private var privateValue: Int = 10
}

extension ExtendedStruct {
    /// 扩展中的方法可以访问私有成员
    func getPrivateValue() -> Int {
        return privateValue
    }
}

// ====================
// 协议的访问级别 - Swift 1.0
// ====================

/// 公开协议
public protocol PublicProtocol {
    var name: String { get }
    func doSomething()
}

/// 内部协议
protocol InternalProtocol {
    func internalMethod()
}

// ====================
// 单例模式的访问控制 - Swift 1.0
// ====================

class Singleton {
    /// 共享实例
    static let shared = Singleton()

    /// 私有构造器，防止外部创建实例
    private init() {
        print("单例已创建")
    }

    func doWork() {
        print("单例工作中...")
    }
}

Singleton.shared.doWork()
// let another = Singleton()  // ❌ 私有构造器

// ====================
// 访问级别的最佳实践 - Swift 1.0
// ====================
/*
 1. 默认使用 internal
 2. API 使用 public 或 open
 3. 实现细节使用 private
 4. 单元测试使用 @testable import
 5. getter 和 setter 可以有不同的访问级别
 */

print("\n访问控制示例完成")
