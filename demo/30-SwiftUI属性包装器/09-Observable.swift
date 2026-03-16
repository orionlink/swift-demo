// MARK: - @Observable 宏（iOS 17+ / macOS 14+）
// Swift 5.9 引入的 Observation 框架
// 替代传统的 ObservableObject 协议

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 @Observable 知识点                                        │
├─────────────────────────────────────────────────────────────┤
│ 定义：@Observable 是 Swift 5.9 的宏，用于自动实现观察机制   │
│                                                             │
│ 优势：                                                      │
│ 1. 简化代码：不需要 @Published，所有属性自动可观察           │
│ 2. 精确更新：只更新实际使用的属性，而非整个视图              │
│ 3. 更高性能：编译器优化，减少不必要的渲染                    │
│ 4. 更简洁：不需要遵循 ObservableObject 协议                  │
│                                                             │
│ 要求：iOS 17+ / macOS 14+ / watchOS 10+ / tvOS 17+         │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 基础示例

@Observable
class CounterViewModel {
    var count = 0
    var step = 1
    
    // 不需要 @Published！所有属性自动可观察
    
    func increment() {
        count += step
    }
    
    func reset() {
        count = 0
    }
}

struct ObservableBasicDemo: View {
    @State private var viewModel = CounterViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("计数: \(viewModel.count)")
                .font(.largeTitle)
            
            Stepper("步长: \(viewModel.step)", value: $viewModel.step)
            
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

// MARK: - 与 ObservableObject 对比

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 代码对比：ObservableObject vs @Observable                │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 传统方式（iOS 13+）：                                       │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ class OldViewModel: ObservableObject {                  │ │
│ │     @Published var count = 0                            │ │
│ │     @Published var name = ""                            │ │
│ │     @Published var items: [Item] = []                   │ │
│ │ }                                                       │ │
│ │                                                         │ │
│ │ struct OldView: View {                                  │ │
│ │     @StateObject var viewModel = OldViewModel()         │ │
│ │     var body: some View {                               │ │
│ │         Text("\(viewModel.count)")                      │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 新方式（iOS 17+）：                                         │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ @Observable                                              │ │
│ │ class NewViewModel {                                    │ │
│ │     var count = 0        // 不需要 @Published           │ │
│ │     var name = ""                                        │ │
│ │     var items: [Item] = []                              │ │
│ │ }                                                       │ │
│ │                                                         │ │
│ │ struct NewView: View {                                  │ │
│ │     @State var viewModel = NewViewModel()               │ │
│ │     var body: some View {                               │ │
│ │         Text("\(viewModel.count)")                      │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 精确更新（关键优势）

@Observable
class UserProfile {
    var firstName = ""
    var lastName = ""
    var age = 0
    var email = ""
}

struct PreciseUpdateDemo: View {
    @State private var profile = UserProfile()
    
    var body: some View {
        VStack {
            // 这个视图只会在 firstName 或 lastName 变化时更新
            NameView(firstName: profile.firstName, lastName: profile.lastName)
            
            // 这个视图只会在 age 变化时更新
            AgeView(age: profile.age)
            
            // 这个视图只会在 email 变化时更新
            EmailView(email: profile.email)
            
            Divider()
            
            // 控制面板
            VStack {
                TextField("名", text: $profile.firstName)
                TextField("姓", text: $profile.lastName)
                Stepper("年龄: \(profile.age)", value: $profile.age)
                TextField("邮箱", text: $profile.email)
            }
            .textFieldStyle(.roundedBorder)
        }
        .padding()
    }
}

struct NameView: View {
    let firstName: String
    let lastName: String
    
    var body: some View {
        Text("全名: \(firstName) \(lastName)")
            .onAppear { print("NameView 更新") }
    }
}

struct AgeView: View {
    let age: Int
    
    var body: some View {
        Text("年龄: \(age)")
            .onAppear { print("AgeView 更新") }
    }
}

struct EmailView: View {
    let email: String
    
    var body: some View {
        Text("邮箱: \(email)")
            .onAppear { print("EmailView 更新") }
    }
}

// MARK: - @Observable 的属性控制

@Observable
class ConfigurableModel {
    // 默认所有属性都可观察
    var observed = ""
    
    // 使用 @ObservationIgnored 排除某些属性
    @ObservationIgnored
    var notObserved = ""
    
    // 计算属性自动依赖其使用的存储属性
    var fullName: String {
        "\(firstName) \(lastName)"
    }
    
    var firstName = ""
    var lastName = ""
}

// MARK: - 环境中使用 @Observable

@Observable
class AppState {
    var isLoggedIn = false
    var userName = ""
    var theme = Theme.light
    
    enum Theme {
        case light, dark
    }
}

struct ObservableEnvironmentDemo: View {
    @State private var appState = AppState()
    
    var body: some View {
        NavigationView {
            ContentView()
        }
        // 直接传递 @Observable 对象
        .environment(appState)
    }
}

struct ContentView: View {
    @Environment(AppState.self) var appState
    
    var body: some View {
        VStack {
            if appState.isLoggedIn {
                Text("欢迎, \(appState.userName)")
            } else {
                Text("请登录")
            }
            
            NavigationLink("设置") {
                SettingsContentView()
            }
        }
    }
}

struct SettingsContentView: View {
    @Environment(AppState.self) var appState
    
    var body: some View {
        Form {
            Toggle("深色模式", isOn: Binding(
                get: { appState.theme == .dark },
                set: { appState.theme = $0 ? .dark : .light }
            ))
        }
    }
}

// MARK: - 绑定到 @Observable 属性

@Observable
class FormModel {
    var username = ""
    var email = ""
    var agreeToTerms = false
}

struct FormBindingDemo: View {
    @State private var model = FormModel()
    
    var body: some View {
        Form {
            Section("注册") {
                TextField("用户名", text: $model.username)
                TextField("邮箱", text: $model.email)
                Toggle("同意条款", isOn: $model.agreeToTerms)
            }
            
            Section {
                Button("提交") {
                    print("提交: \(model.username), \(model.email)")
                }
                .disabled(!model.agreeToTerms || model.username.isEmpty)
            }
        }
    }
}

// MARK: - 集合类型

@Observable
class TodoListModel {
    var items: [TodoItem] = []
    
    struct TodoItem: Identifiable {
        let id = UUID()
        var title: String
        var isCompleted = false
    }
    
    func add(_ title: String) {
        items.append(TodoItem(title: title))
    }
    
    func toggle(_ item: TodoItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isCompleted.toggle()
        }
    }
}

struct TodoListDemo: View {
    @State private var model = TodoListModel()
    @State private var newTodo = ""
    
    var body: some View {
        NavigationView {
            VStack {
                List {
                    ForEach(model.items) { item in
                        HStack {
                            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                .onTapGesture {
                                    model.toggle(item)
                                }
                            Text(item.title)
                                .strikethrough(item.isCompleted)
                        }
                    }
                }
                
                HStack {
                    TextField("新任务", text: $newTodo)
                    Button("添加") {
                        if !newTodo.isEmpty {
                            model.add(newTodo)
                            newTodo = ""
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("待办事项")
        }
    }
}

// MARK: - 迁移指南

/*
┌─────────────────────────────────────────────────────────────┐
│ 📋 从 ObservableObject 迁移到 @Observable                    │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. 移除 ObservableObject 协议遵循                           │
│    class ViewModel: ObservableObject  →  @Observable        │
│    class ViewModel                                          │
│                                                             │
│ 2. 移除 @Published                                          │
│    @Published var count = 0  →  var count = 0               │
│                                                             │
│ 3. 更新视图中的属性包装器                                   │
│    @StateObject  →  @State                                  │
│    @ObservedObject  →  @Bindable 或直接使用                 │
│    @EnvironmentObject  →  @Environment                      │
│                                                             │
│ 4. 绑定语法                                                 │
│    $viewModel.count  保持不变                               │
│                                                             │
│ 示例：                                                      │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ // 旧代码                                               │ │
│ │ class VM: ObservableObject {                            │ │
│ │     @Published var name = ""                            │ │
│ │ }                                                       │ │
│ │ struct View: View {                                     │ │
│ │     @StateObject var vm = VM()                          │ │
│ │     var body: some View {                               │ │
│ │         TextField("", text: $vm.name)                   │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ │                                                         │ │
│ │ // 新代码                                               │ │
│ │ @Observable class VM {                                  │ │
│ │     var name = ""                                       │ │
│ │ }                                                       │ │
│ │ struct View: View {                                     │ │
│ │     @State var vm = VM()                                │ │
│ │     var body: some View {                               │ │
│ │         TextField("", text: $vm.name)                   │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - @Bindable 详解

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 @Bindable 属性包装器                                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ @Bindable 用于在视图参数中接收 @Observable 对象             │
│                                                             │
│ struct ChildView: View {                                    │
│     @Bindable var model: MyModel                            │
│                                                             │
│     var body: some View {                                   │
│         TextField("", text: $model.name)                    │
│     }                                                       │
│ }                                                           │
│                                                             │
│ // 调用方式                                                  │
│ ChildView(model: myModel)                                   │
│                                                             │
│ 注意：                                                      │
│ • @Bindable 只用于参数传递                                  │
│ • 在视图内部创建用 @State                                    │
│ • 需要绑定语法时才需要 @Bindable                            │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 完整对比表

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 完整对比表                                                │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ ObservableObject │ @Observable           │
├──────────────────┼──────────────────┼───────────────────────┤
│ 最小版本         │ iOS 13           │ iOS 17                │
│ 标记属性         │ @Published       │ 不需要                │
│ 视图持有         │ @StateObject     │ @State                │
│ 视图引用         │ @ObservedObject  │ @Bindable             │
│ 环境传递         │ @EnvironmentObj  │ @Environment          │
│ 更新粒度         │ 整个对象         │ 单个属性              │
│ 性能             │ 较低             │ 更高                  │
│ 代码量           │ 较多             │ 较少                  │
│ 计算属性         │ 不自动追踪       │ 自动追踪依赖          │
└──────────────────┴──────────────────┴───────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ @Observable 要点总结                                      │
├─────────────────────────────────────────────────────────────┤
│ 1. iOS 17+ 的新观察机制，替代 ObservableObject              │
│ 2. 不需要 @Published，所有属性自动可观察                     │
│ 3. 使用 @State 持有，@Bindable 传递，@Environment 共享       │
│ 4. 精确更新：只更新使用到属性的视图                          │
│ 5. 计算属性自动追踪其依赖的存储属性                          │
│ 6. 使用 @ObservationIgnored 排除不需要观察的属性             │
│ 7. 性能更好，代码更简洁                                      │
└─────────────────────────────────────────────────────────────┘
*/
