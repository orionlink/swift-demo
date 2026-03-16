// MARK: - ObservableObject 协议与 @Published
// 用于创建可观察的引用类型数据模型
// 当数据变化时自动通知 SwiftUI 更新视图

import SwiftUI
import Combine

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 ObservableObject 知识点                                   │
├─────────────────────────────────────────────────────────────┤
│ 定义：ObservableObject 是一个协议，用于创建可观察的对象      │
│                                                             │
│ 组成部分：                                                  │
│ 1. ObservableObject 协议：类遵循此协议                       │
│ 2. @Published 属性包装器：标记需要发布变化的属性             │
│ 3. objectWillChange：自动合成的发布者                       │
│                                                             │
│ 工作流程：                                                  │
│ @Published 属性变化 → 发布通知 → SwiftUI 监听 → 更新视图    │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 基础示例

class CounterViewModel: ObservableObject {
    // @Published 会自动在值改变时发布通知
    @Published var count = 0
    @Published var step = 1
    
    // 不加 @Published 的属性不会触发更新
    var internalState = ""
    
    func increment() {
        count += step
    }
    
    func reset() {
        count = 0
    }
}

struct ObservableObjectDemo: View {
    @StateObject private var viewModel = CounterViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("计数: \(viewModel.count)")
                .font(.largeTitle)
            
            Stepper("步长: \(viewModel.step)", value: $viewModel.step)
                .padding()
            
            HStack {
                Button("增加") {
                    viewModel.increment()
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
                
                Button("重置") {
                    viewModel.reset()
                }
                .padding()
                .background(Color.gray)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
        }
        .padding()
    }
}

// MARK: - @Published 工作原理

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 @Published 内部实现原理                                   │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ class ViewModel: ObservableObject {                         │
│     @Published var name: String                             │
│ }                                                           │
│                                                             │
│ 等价于：                                                    │
│ class ViewModel: ObservableObject {                         │
│     var name: String {                                      │
│         willSet {                                           │
│             objectWillChange.send()  // 发送通知            │
│         }                                                   │
│     }                                                       │
│ }                                                           │
│                                                             │
│ 流程：                                                      │
│ 1. 属性即将改变（willSet）                                  │
│ 2. objectWillChange.send() 发送通知                        │
│ 3. SwiftUI 监听到通知                                       │
│ 4. 在主线程异步刷新视图                                     │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 实际应用：用户管理

class UserManager: ObservableObject {
    @Published var currentUser: User?
    @Published var isLoggedIn: Bool = false
    @Published var errorMessage: String?
    
    struct User {
        let id: Int
        var name: String
        var email: String
    }
    
    func login(email: String, password: String) {
        // 模拟登录
        if password == "123456" {
            currentUser = User(id: 1, name: "张三", email: email)
            isLoggedIn = true
            errorMessage = nil
        } else {
            errorMessage = "密码错误"
            isLoggedIn = false
        }
    }
    
    func logout() {
        currentUser = nil
        isLoggedIn = false
    }
    
    func updateName(_ newName: String) {
        currentUser?.name = newName
        // @Published 会自动检测到 currentUser 的变化吗？
        // 不会！需要手动触发或使用不同的方式
    }
}

// MARK: - 重要：@Published 的局限性

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ @Published 的重要注意事项                                 │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ @Published 只监听属性本身的改变，不监听属性内容的改变       │
│                                                             │
│ 情况1：直接赋值 - ✅ 会触发更新                             │
│    @Published var user = User()                             │
│    user = User(name: "新用户")  // 触发                     │
│                                                             │
│ 情况2：修改属性内部 - ❌ 不会触发更新                       │
│    @Published var user = User()                             │
│    user.name = "新名字"         // 不触发！                 │
│                                                             │
│ 解决方案：                                                  │
│    user = User(name: "新名字", ...)  // 重新赋值            │
│    或使用 objectWillChange.send() 手动触发                  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 集合类型的 @Published

class TodoViewModel: ObservableObject {
    // 数组的增删改会触发更新
    @Published var todos: [Todo] = []
    
    struct Todo: Identifiable {
        let id = UUID()
        var title: String
        var isCompleted: Bool = false
    }
    
    func addTodo(_ title: String) {
        todos.append(Todo(title: title))
        // ✅ 数组追加会触发更新
    }
    
    func removeTodo(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
        // ✅ 数组删除会触发更新
    }
    
    func toggleTodo(_ todo: Todo) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            // ⚠️ 修改数组元素的属性不会自动触发！
            todos[index].isCompleted.toggle()
            
            // 解决方案1：重新赋值元素
            // let updatedTodo = todos[index]
            // todos[index] = updatedTodo
            
            // 解决方案2：手动触发（需要在主线程）
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
}

// MARK: - 正确的做法：值类型嵌套

class BetterTodoViewModel: ObservableObject {
    @Published var todos: [TodoItem] = []
    
    struct TodoItem: Identifiable {
        let id: UUID
        var title: String
        var isCompleted: Bool
        
        init(title: String) {
            self.id = UUID()
            self.title = title
            self.isCompleted = false
        }
        
        // 提供一个修改方法，返回新实例
        func toggled() -> TodoItem {
            var copy = self
            copy.isCompleted.toggle()
            return copy
        }
    }
    
    func toggleTodo(at index: Int) {
        // 正确做法：替换整个元素
        todos[index] = todos[index].toggled()
    }
}

// MARK: - 手动触发更新

class ManualUpdateViewModel: ObservableObject {
    var data: [String] = [] {
        willSet {
            // 手动发送更新通知
            objectWillChange.send()
        }
    }
    
    // 或者使用 Combine 的方式
    func updateData() {
        // 在主线程发送通知
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
}

// MARK: - 多个 @Published 属性

class SettingsViewModel: ObservableObject {
    @Published var isDarkMode = false
    @Published var notificationsEnabled = true
    @Published var language = "zh-Hans"
    @Published var fontSize: CGFloat = 16
    
    // 任何一个属性改变都会触发视图更新
}

struct SettingsView: View {
    @StateObject private var settings = SettingsViewModel()
    
    var body: some View {
        Form {
            Toggle("深色模式", isOn: $settings.isDarkMode)
            Toggle("通知", isOn: $settings.notificationsEnabled)
            
            Picker("语言", selection: $settings.language) {
                Text("中文").tag("zh-Hans")
                Text("English").tag("en")
            }
            
            Stepper("字体大小: \(Int(settings.fontSize))", value: $settings.fontSize, in: 12...24)
        }
    }
}

// MARK: - ObservableObject vs @Observable

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 ObservableObject vs @Observable (iOS 17+)                │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ ObservableObject │ @Observable (iOS 17+) │
├──────────────────┼──────────────────┼───────────────────────┤
│ 语法             │ 需要遵循协议     │ 只需添加宏            │
│ @Published       │ 必须             │ 不需要                │
│ 精确更新         │ 整个视图重绘     │ 只更新相关部分        │
│ 性能             │ 较低             │ 更高                  │
│ 兼容性           │ iOS 13+          │ iOS 17+               │
│ 嵌套类型         │ 需要手动处理     │ 自动支持              │
└──────────────────┴──────────────────┴───────────────────────┘

iOS 17+ 推荐使用 @Observable：

@Observable
class NewViewModel {
    var count = 0  // 自动可观察，不需要 @Published
    var name = ""
}
*/

// MARK: - 使用 Combine 进行高级操作

import Combine

class SearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var results: [String] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // 防抖：用户停止输入后才搜索
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] text in
                self?.performSearch(query: text)
            }
            .store(in: &cancellables)
    }
    
    private func performSearch(query: String) {
        // 模拟搜索
        if query.isEmpty {
            results = []
        } else {
            results = ["结果1", "结果2", "结果3"].filter { $0.contains(query) }
        }
    }
}

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ ObservableObject 与 @Published 要点总结                   │
├─────────────────────────────────────────────────────────────┤
│ 1. ObservableObject 用于创建可观察的引用类型模型             │
│ 2. @Published 标记需要触发视图更新的属性                     │
│ 3. 只监听属性赋值，不监听属性内部变化                        │
│ 4. 数组/字典的增删会触发，元素内部修改不会                   │
│ 5. 可以手动调用 objectWillChange.send() 触发更新            │
│ 6. iOS 17+ 推荐使用 @Observable 宏替代                       │
│ 7. 可以结合 Combine 进行防抖、过滤等高级操作                 │
└─────────────────────────────────────────────────────────────┘
*/
