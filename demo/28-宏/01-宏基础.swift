// MARK: - 宏基础
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 宏 (Macros) - Swift 5.9+                   │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 宏在编译时展开，生成代码                                  │
 │ 2. 减少样板代码，提高开发效率                                │
 │ 3. 分为独立宏和附加宏                                       │
 │                                                             │
 │ ⭐️ 宏的类型：                                                │
 │ - 独立宏 (Freestanding)：#macroName，独立生成代码            │
 │ - 附加宏 (Attached)：@MacroName，附加到声明上                │
 │                                                             │
 │ ⚠️ 注意事项：                                                │
 │ - 宏在编译时执行，不是运行时                                 │
 │ - 宏的参数必须是编译时常量                                   │
 │ - 宏定义需要单独的 target（宏包）                            │
 │                                                             │
 │ 📝 Swift 5.9 内置宏：                                       │
 │ - #function, #file, #line, #column                         │
 │ - #filePath, #fileID, #callAsFunction                      │
 │ - #warning, #error                                          │
 │ - #selector, #keyPath                                       │
 │ - #colorLiteral, #imageLiteral, #fileLiteral               │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 内置表达式宏 - Swift 1.0+
// ====================
/*
 💡 核心概念：内置独立宏
 - 在编译时展开为具体值
 - 常用于调试和日志
 
 📋 常用内置宏：
 - #function：当前函数/方法名
 - #file：当前文件路径（完整路径）
 - #filePath：同 #file
 - #fileID：文件标识符（模块/文件名）
 - #line：当前行号
 - #column：当前列号
 */

func logInfo(_ message: String,
             function: String = #function,
             file: String = #fileID,
             line: Int = #line) {
    print("[\(file):\(line)] \(function): \(message)")
}

func exampleFunction() {
    logInfo("这是一条日志")  // [01-宏基础.swift:32] exampleFunction(): 这是一条日志
}

exampleFunction()

// 获取当前位置信息
let currentFunction = #function
let currentFile = #file
let currentLine = #line
let currentColumn = #column
let currentFileID = #fileID

print("函数: \(currentFunction)")
print("文件ID: \(currentFileID)")

// ====================
// 编译时诊断宏 - Swift 5.9
// ====================
/*
 💡 核心概念：#warning 和 #error
 - #warning：生成编译警告
 - #error：生成编译错误（阻止编译）
 
 ⚠️ 注意：
 - 这些宏在编译时执行
 - #error 会阻止编译继续
 */

#warning("TODO: 需要优化这个函数的性能")

// 取消注释下面的代码会导致编译错误
// #error("这个功能尚未实现")

// 条件性使用 #warning
let debugMode = true
#if DEBUG
// #warning("Debug 模式已启用")
#endif

// ====================
// Selector 和 KeyPath 宏 - Swift 2.0+
// ====================
/*
 💡 核心概念：#selector 和 #keyPath
 - #selector：创建 Objective-C 选择器
 - #keyPath：创建键路径字符串
 
 ⚠️ 注意：
 - 目标必须暴露给 Objective-C（@objc）
 - 用于与 Objective-C API 交互
 */

@objc class Button: NSObject {
    @objc dynamic var title: String = ""
    @objc dynamic var isEnabled: Bool = true
    
    @objc func tap() {
        print("Button tapped")
    }
    
    @objc func setTitle(_ title: String) {
        self.title = title
    }
}

let button = Button()

// 使用 #selector
let tapSelector = #selector(Button.tap)
let setTitleSelector = #selector(Button.setTitle(_:))

// 在 Timer 或 GestureRecognizer 中使用
// Timer.scheduledTimer(timeInterval: 1, target: button, selector: tapSelector, userInfo: nil, repeats: true)

// 使用 #keyPath
let titleKeyPath = #keyPath(Button.title)
let enabledKeyPath = #keyPath(Button.isEnabled)

button.setValue("Click Me", forKey: titleKeyPath)
print(button.value(forKey: titleKeyPath) ?? "")  // "Click Me"

// ====================
// 字面量宏 - Swift 3.0+
// ====================
/*
 💡 核心概念：资源字面量宏
 - #colorLiteral：颜色字面量
 - #imageLiteral：图片字面量
 - #fileLiteral：文件字面量
 
 ⚠️ 注意：
 - 主要在 Xcode 中使用
 - 提供可视化编辑器
 */

// #colorLiteral 在 Xcode 中显示颜色选择器
// let myColor = #colorLiteral(red: 1, green: 0.5, blue: 0, alpha: 1)

// #imageLiteral 在 Xcode 中显示图片选择器
// let myImage = #imageLiteral(resourceName: "example.png")

// 手动写法（等价于上面）
// let myColor = UIColor(red: 1, green: 0.5, blue: 0, alpha: 1)

// ====================
// 可用性检查宏 - Swift 2.0+
// ====================
/*
 💡 核心概念：#available 和 #unavailable
 - 检查 API 在当前平台的可用性
 - 避免在低版本系统上调用高版本 API
 */

if #available(iOS 16, macOS 13, *) {
    // iOS 16+ 或 macOS 13+ 的代码
    print("支持最新 API")
} else {
    // 低版本的回退代码
    print("使用旧 API")
}

// 在函数声明中使用
@available(iOS 15, macOS 12, *)
func newFeature() {
    print("这是 iOS 15+ / macOS 12+ 的新功能")
}

// #unavailable（Swift 5.6+）
if #unavailable(iOS 16) {
    // iOS 16 以下的回退代码
    print("需要回退处理")
}

// ====================
// String 插值宏 - Swift 5.9
// ====================
/*
 💡 核心概念：自定义字符串插值
 - 使用 #interpolation 宏
 - 扩展字符串插值功能
 */

// ====================
// Freestanding 宏示例 - Swift 5.9
// ====================
/*
 💡 核心概念：独立宏（Freestanding Macro）
 - 以 # 开头
 - 独立生成代码
 - 不附加到任何声明上
 
 📋 类型：
 - expression：生成表达式
 - declaration：生成声明
 
 ⚠️ 注意：自定义宏需要单独的宏包（macro target）
 以下示例展示如何声明宏（实际使用需要在宏包中实现）
 */

// 假设我们有一个 #stringify 宏（需要宏包实现）
// #stringify(a + b) → (a + b, "a + b")

// 假设我们有一个 #URL 宏（需要宏包实现）
// #URL("https://example.com") → URL(string: "https://example.com")!

// ====================
// Attached 宏示例 - Swift 5.9
// ====================
/*
 💡 核心概念：附加宏（Attached Macro）
 - 以 @ 开头
 - 附加到声明上，生成额外代码
 - 减少样板代码
 
 📋 类型：
 - @attached(member)：添加成员
 - @attached(memberAttribute)：为成员添加属性
 - @attached(conformance)：添加协议遵循
 - @attached(peer)：添加对等声明
 - @attached(accessor)：添加访问器
 - @attached(extension)：添加扩展
 
 以下展示常见的附加宏使用示例
 */

// ====================
// @Observable 宏 - Swift 5.9
// ====================
/*
 💡 概念：@Observable 宏（SwiftUI）
 - 自动生成观察代码
 - 简化状态管理
 - 替代 ObservableObject
 
 ⚠️ 注意：需要 iOS 17+ / macOS 14+
 */

// 示例（需要 iOS 17+）：
/*
@Observable
class ViewModel {
    var count = 0
    var name = ""
    var isLoading = false
    
    func increment() {
        count += 1
    }
}
*/

// 传统方式对比（iOS 15/16）：
import Combine

class TraditionalViewModel: ObservableObject {
    @Published var count = 0
    @Published var name = ""
    @Published var isLoading = false
    
    func increment() {
        count += 1
    }
}

// ====================
// @Model 宏 - SwiftData
// ====================
/*
 💡 概念：@Model 宏（SwiftData）
 - 自动生成持久化代码
 - 简化 Core Data 使用
 - Swift 5.9 / iOS 17+
 
 ⚠️ 注意：需要 iOS 17+
 */

// 示例（需要 iOS 17+）：
/*
import SwiftData

@Model
class TodoItem {
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    
    init(title: String, isCompleted: Bool = false, createdAt: Date = .now) {
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}
*/

// ====================
// 宏的组合使用 - Swift 5.9
// ====================
/*
 💡 概念：多个宏可以组合使用
 - 宏会按顺序展开
 - 注意宏之间的依赖关系
 */

// 示例（需要 iOS 17+）：
/*
@Observable
@MainActor
class AppState {
    var user: User?
    var settings: Settings = .default
    
    func loadUser() async throws {
        // ...
    }
}
*/

// ====================
// 常见第三方宏
// ====================
/*
 📋 常见的第三方宏库：
 
 1. swift-syntax（Apple 官方）
    - 宏开发的基础库
    - 提供语法树操作能力
 
 2. Swift Macros by Point-Free
    - @CasePaths（枚举 case 路径）
    - @Dependency（依赖注入）
 
 3. TCA（The Composable Architecture）
    - @Reducer
    - @ReducerBuilder
 
 4. Vapor
    - @PathParameter
    - @QueryParam
 */

// ====================
// 宏的开发基础 - Swift 5.9
// ====================
/*
 💡 开发自定义宏的步骤：
 
 1. 创建宏包（Macro Target）
    // Package.swift
    .macro(
        name: "MyMacros",
        dependencies: [
            .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
        ]
    )
 
 2. 实现宏类型
    public struct MyMacro: ExpressionMacro {
        public static func expansion(
            of node: some FreestandingMacroExpansionSyntax,
            in context: some MacroExpansionContext
        ) -> ExprSyntax {
            // 返回生成的代码
        }
    }
 
 3. 注册宏
    @main
    struct MyMacroPlugin: CompilerPlugin {
        let providingMacros: [Macro.Type] = [
            MyMacro.self,
        ]
    }
 
 4. 在主 target 中使用
    @freestanding(expression)
    macro myMacro<T>(_ value: T) -> (T, String) = #externalMacro(module: "MyMacros", type: "MyMacro")
 */

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 宏在编译时展开，生成代码                                   │
 │ ✅ 独立宏：#macroName，独立生成代码                           │
 │ ✅ 附加宏：@MacroName，附加到声明上                           │
 │ ✅ 内置宏：#function, #file, #line, #selector, #keyPath      │
 │ ✅ 诊断宏：#warning, #error                                  │
 │ ✅ 可用性：#available, #unavailable                          │
 │                                                             │
 │ 🔍 Swift 5.9 新宏：                                         │
 │   - @Observable（SwiftUI 状态管理）                          │
 │   - @Model（SwiftData 持久化）                               │
 │   - @Bindable, @Query, @Environment                          │
 │                                                             │
 │ ⚠️ 注意事项：                                                │
 │   - 自定义宏需要单独的宏包 target                            │
 │   - 宏在编译时执行，参数必须是编译时常量                       │
 │   - 过度使用宏可能降低代码可读性                              │
 └─────────────────────────────────────────────────────────────┘
 */
