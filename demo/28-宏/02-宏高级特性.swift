// MARK: - 宏高级特性
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 宏高级特性 - Swift 5.9+                     │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 自定义宏的开发流程                                        │
 │ 2. 各类宏的实现方式                                          │
 │ 3. 宏的最佳实践                                              │
 │                                                             │
 │ ⚠️ 重要说明：                                                │
 │ - 本文件展示宏的使用示例和概念                               │
 │ - 自定义宏的实现需要在单独的宏包中进行                        │
 │ - 部分示例需要 iOS 17+ / macOS 14+                           │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 常见的附加宏类型 - Swift 5.9
// ====================
/*
 💡 附加宏（Attached Macros）可以：
 - 为类型添加成员
 - 为成员添加属性
 - 添加协议遵循
 - 生成对等声明
 - 添加访问器
 */

// --------------------
// 1. Member 宏
// --------------------
/*
 💡 @attached(member) 宏
 - 为类型添加新的成员（属性、方法、初始化器等）
 - 常见示例：@Observable, @Model
 
 示例效果（@Observable 展开后）：
 */

// 宏展开前：
/*
@Observable
class Counter {
    var count = 0
}
*/

// 宏展开后（简化版）：
/*
class Counter: Observable {
    var count = 0 {
        willSet {
            self._$observationRegistrar.willSet(self, keyPath: \.count)
        }
        didSet {
            self._$observationRegistrar.didSet(self, keyPath: \.count)
        }
    }
    
    // 自动生成的观察注册器
    @_ConcurrencyMainActor
    nonisolated func register<Observation: ObservableObservation>(
        observation: Observation
    ) {
        // ...
    }
    
    // ... 更多生成代码
}
*/

// --------------------
// 2. MemberAttribute 宏
// --------------------
/*
 💡 @attached(memberAttribute) 宏
 - 为类型的成员添加属性
 - 常用于自动添加 @Published, @MainActor 等
 
 示例：自动为所有属性添加日志
 */

// 假设有 @LogAccess 宏（需要自定义实现）
/*
@LogAccess
class BankAccount {
    var balance: Double = 0  // 自动添加 willSet/didSet 日志
    var owner: String = ""   // 自动添加 willSet/didSet 日文
}
*/

// --------------------
// 3. Conformance 宏
// --------------------
/*
 💡 @attached(conformance) 宏
 - 自动添加协议遵循
 - 生成协议要求的实现
 
 示例：自动实现 Equatable
 */

// 假设有 @AutoEquatable 宏（需要自定义实现）
/*
@AutoEquatable
struct User {
    let id: Int
    let name: String
    // 自动生成 Equatable 实现
}
*/

// 等价于：
/*
struct User: Equatable {
    let id: Int
    let name: String
    
    static func == (lhs: User, rhs: User) -> Bool {
        return lhs.id == rhs.id && lhs.name == rhs.name
    }
}
*/

// --------------------
// 4. Peer 宏
// --------------------
/*
 💡 @attached(peer) 宏
 - 生成与原声明平行的声明
 - 常用于生成辅助类型或扩展
 
 示例：生成 Codable 的 CodingKeys
 */

// 假设有 @CodableKeys 宏（需要自定义实现）
/*
@CodableKeys
struct APIResponse {
    let userId: Int
    let userName: String
    let profileImage: URL
}
*/

// 可能生成：
/*
struct APIResponse: Codable {
    let userId: Int
    let userName: String
    let profileImage: URL
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case userName = "user_name"
        case profileImage = "profile_image"
    }
}
*/

// --------------------
// 5. Accessor 宏
// --------------------
/*
 💡 @attached(accessor) 宏
 - 为属性添加访问器（get, set, willSet, didSet）
 - 常用于属性包装器
 
 示例：@AppStorage（SwiftUI）
 */

import Foundation

// 模拟 @AppStorage 的效果
/*
@AppStorage("username") var username: String = ""
*/

// 展开后：
/*
@UserDefaults.Backed(key: "username") var username: String = "" {
    willSet {
        // 访问器代码
    }
    didSet {
        UserDefaults.standard.set(newValue, forKey: "username")
    }
}
*/

// ====================
// 常见的独立宏示例 - Swift 5.9
// ====================

// --------------------
// 1. 表达式宏
// --------------------
/*
 💡 expression 宏
 - 生成一个表达式
 - 返回一个值
 
 示例：#stringify 宏
 */

// 假设的 #stringify 宏（Apple 示例）
// #stringify(a + b) 展开为 (a + b, "a + b")

// 使用示例（需要宏包实现）：
// let result = #stringify(1 + 2)
// // result = (3, "1 + 2")

// --------------------
// 2. 声明宏
// --------------------
/*
 💡 declaration 宏
 - 生成声明（函数、类、属性等）
 - 不返回值，而是生成代码
 
 示例：#declareEnum 宏
 */

// 假设的宏（自定义实现）：
// #declareEnum("Color", ["red", "green", "blue"])
// 展开为：
/*
enum Color: String, CaseIterable {
    case red
    case green
    case blue
}
*/

// ====================
// 宏的组合使用 - Swift 5.9
// ====================
/*
 💡 多个宏可以组合使用，按顺序展开
 
 ⚠️ 注意展开顺序：
 1. Peer 宏
 2. MemberAttribute 宏
 3. Member 宏
 4. Conformance 宏
 */

// 示例：组合多个宏
/*
@Observable
@MainActor
final class Store {
    @ObservationIgnored
    private var cache: [String: Any] = [:]
    
    var items: [Item] = []
    var isLoading = false
    
    func load() async {
        isLoading = true
        // ...
        isLoading = false
    }
}
*/

// ====================
// SwiftData 宏详解 - iOS 17+
// ====================
/*
 💡 SwiftData 使用宏简化 Core Data
 
 @Model 宏展开后：
 1. 添加 PersistentModel 协议
 2. 生成 Schema
 3. 添加 @Attribute 和 @Relationship 支持
 4. 生成初始化器
 */

// 示例（需要 iOS 17+）：
/*
import SwiftData

@Model
final class Article {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var isPublished: Bool
    
    @Relationship(deleteRule: .cascade)
    var comments: [Comment]
    
    init(title: String, content: String) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.createdAt = .now
        self.isPublished = false
        self.comments = []
    }
}

@Model
final class Comment {
    var id: UUID
    var text: String
    var article: Article?
    
    init(text: String, article: Article? = nil) {
        self.id = UUID()
        self.text = text
        self.article = article
    }
}
*/

// ====================
// SwiftUI 宏详解 - iOS 17+
// ====================

// --------------------
// @Observable 宏
// --------------------
/*
 💡 @Observable 替代 ObservableObject
 - 自动追踪属性变化
 - 更细粒度的更新
 - 更简洁的代码
 */

// 传统方式（iOS 15/16）：
/*
class OldViewModel: ObservableObject {
    @Published var count = 0
    @Published var name = ""
}
*/

// 新方式（iOS 17+）：
/*
@Observable
class NewViewModel {
    var count = 0
    var name = ""
    
    // 可以排除某些属性
    @ObservationIgnored
    var temporaryCache: [String: Any] = [:]
}
*/

// --------------------
// @Bindable 宏
// --------------------
/*
 💡 @Bindable 在 View 中使用
 - 创建可绑定的引用
 - 用于传递 @Observable 对象
 */

// 示例（iOS 17+）：
/*
struct ContentView: View {
    @Bindable var viewModel: NewViewModel
    
    var body: some View {
        TextField("Name", text: $viewModel.name)
    }
}
*/

// --------------------
// @Environment 宏
// --------------------
/*
 💡 @Environment 扩展
 - 可以存储 @Observable 对象
 - 使用 @Observable + @Environment 配合
 */

// 示例（iOS 17+）：
/*
@Observable
class AppState {
    var user: User?
    var theme: Theme = .light
}

struct MyApp: App {
    @State private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
        }
    }
}

struct ContentView: View {
    @Environment(AppState.self) var appState
    
    var body: some View {
        Text("Hello, \(appState.user?.name ?? "Guest")")
    }
}
*/

// ====================
// 宏的调试 - Swift 5.9
// ====================
/*
 💡 调试宏展开结果
 
 方法1：Xcode 中右键点击宏 → "Expand Macro"
 
 方法2：命令行使用 swiftc
 swiftc -dump-macro-expansions MyFile.swift
 
 方法3：在宏实现中添加调试输出
 */

// ====================
// 宏的性能考虑 - Swift 5.9
// ====================
/*
 💡 宏的性能影响
 
 编译时：
 - 宏展开增加编译时间
 - 复杂宏可能显著增加编译时间
 - 使用 -debug-macro-expansion 查看展开结果
 
 运行时：
 - 宏展开在编译时完成，不影响运行时性能
 - 生成的代码与手写代码性能相同
 
 最佳实践：
 1. 避免过度使用宏
 2. 保持宏的简单性
 3. 为宏添加完整的文档
 4. 编写宏的单元测试
 */

// ====================
// 宏的最佳实践 - Swift 5.9
// ====================
/*
 💡 宏使用建议
 
 ✅ 推荐使用：
 - 标准库和官方框架提供的宏
 - 减少重复样板代码
 - 增强类型安全
 
 ⚠️ 谨慎使用：
 - 复杂的自定义宏
 - 过度抽象的宏
 - 不透明的宏（难以理解展开结果）
 
 ❌ 避免：
 - 用宏替代正常的函数
 - 创建难以调试的宏
 - 在宏中执行复杂逻辑
 
 📋 代码审查时：
 - 检查宏展开结果
 - 确保宏不引入意外行为
 - 验证宏的文档完整性
 */

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 附加宏：member, memberAttribute, conformance, peer       │
 │ ✅ 独立宏：expression, declaration                          │
 │ ✅ SwiftUI 宏：@Observable, @Bindable                        │
 │ ✅ SwiftData 宏：@Model, @Attribute, @Relationship           │
 │                                                             │
 │ 🔍 宏展开顺序：                                              │
 │   1. Peer 宏                                                │
 │   2. MemberAttribute 宏                                     │
 │   3. Member 宏                                              │
 │   4. Conformance 宏                                         │
 │                                                             │
 │ ⚠️ 注意事项：                                                │
 │   - 宏在编译时展开，需要单独的宏包                           │
 │   - 使用 Xcode 的 "Expand Macro" 功能查看展开结果            │
 │   - 保持宏简单，避免过度使用                                  │
 └─────────────────────────────────────────────────────────────┘
 */
