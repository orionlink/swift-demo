// MARK: - SwiftUI 属性包装器完整总结
// 汇总所有常用属性包装器的用法和选择指南

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 SwiftUI 属性包装器全景图                                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │                    状态管理                              │ │
│ ├─────────────────────────────────────────────────────────┤ │
│ │ @State          本地值类型状态                           │ │
│ │ @Binding        双向绑定引用                             │ │
│ │ @StateObject    拥有 ObservableObject                   │ │
│ │ @ObservedObject 引用 ObservableObject                   │ │
│ │ @Observable     (iOS 17+) 新观察机制                    │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │                    数据共享                              │ │
│ ├─────────────────────────────────────────────────────────┤ │
│ │ @EnvironmentObject  共享 ObservableObject               │ │
│ │ @Environment        读取环境值                          │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │                    持久化                                │ │
│ ├─────────────────────────────────────────────────────────┤ │
│ │ @AppStorage     UserDefaults 持久化                     │ │
│ │ @SceneStorage   场景状态恢复                            │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │                    交互                                  │ │
│ ├─────────────────────────────────────────────────────────┤ │
│ │ @FocusState     焦点管理                                │ │
│ │ @GestureState   手势临时状态                            │ │
│ │ @ScaledMetric   动态字体缩放                            │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │                    数据模型                              │ │
│ ├─────────────────────────────────────────────────────────┤ │
│ │ @Published      发布属性变化                            │ │
│ │ @Bindable       (iOS 17+) 绑定 Observable              │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 完整对比表

/*
┌──────────────────────────────────────────────────────────────────────────┐
│ 📊 属性包装器完整对比表                                                   │
├─────────────────────┬────────────┬─────────────┬─────────────┬──────────┤
│ 属性包装器           │ 数据类型   │ 持久化      │ 所有权      │ 版本要求 │
├─────────────────────┼────────────┼─────────────┼─────────────┼──────────┤
│ @State              │ 值类型     │ ❌          │ 视图拥有    │ iOS 13   │
│ @Binding            │ 任意       │ ❌          │ 外部拥有    │ iOS 13   │
│ @StateObject        │ 引用类型   │ ❌          │ 视图拥有    │ iOS 14   │
│ @ObservedObject     │ 引用类型   │ ❌          │ 外部拥有    │ iOS 13   │
│ @EnvironmentObject  │ 引用类型   │ ❌          │ 环境拥有    │ iOS 13   │
│ @Environment        │ 任意       │ ❌          │ 环境拥有    │ iOS 13   │
│ @AppStorage         │ PropertyList│ ✅         │ 系统拥有    │ iOS 14   │
│ @SceneStorage       │ 任意       │ 场景级别   │ 系统拥有    │ iOS 14   │
│ @FocusState         │ Bool/Enum  │ ❌          │ 视图拥有    │ iOS 15   │
│ @GestureState       │ 任意       │ ❌          │ 视图拥有    │ iOS 13   │
│ @Observable         │ 类类型     │ ❌          │ 视图拥有    │ iOS 17   │
│ @Bindable           │ 类类型     │ ❌          │ 外部拥有    │ iOS 17   │
│ @Published          │ 任意       │ ❌          │ 对象拥有    │ iOS 13   │
└─────────────────────┴────────────┴─────────────┴─────────────┴──────────┘
*/

// MARK: - 选择决策树

/*
┌─────────────────────────────────────────────────────────────┐
│ 🌳 属性包装器选择决策树                                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 需要管理什么类型的数据？                                    │
│ │                                                           │
│ ├─► 值类型（Int, String, Struct...）                       │
│ │   │                                                       │
│ │   ├─► 只在当前视图使用 ──► @State                        │
│ │   │                                                       │
│ │   ├─► 需要传递给子视图 ──► @Binding（子视图）             │
│ │   │                                                       │
│ │   ├─► 需要持久化 ──► @AppStorage                         │
│ │   │                                                       │
│ │   └─► 需要跨视图层级共享 ──► @Environment(\.key)         │
│ │                                                           │
│ ├─► 引用类型（ObservableObject 类）                        │
│ │   │                                                       │
│ │   ├─► iOS 17+ ──► @Observable + @State                   │
│ │   │                                                       │
│ │   └─► iOS 13-16                                           │
│ │       │                                                   │
│ │       ├─► 视图自己创建 ──► @StateObject                   │
│ │       │                                                   │
│ │       ├─► 外部传入 ──► @ObservedObject                    │
│ │       │                                                   │
│ │       └─► 全局共享 ──► @EnvironmentObject                 │
│ │                                                           │
│ └─► 特殊场景                                                │
│     │                                                       │
│     ├─► 焦点管理 ──► @FocusState                           │
│     │                                                       │
│     ├─► 手势状态 ──► @GestureState                         │
│     │                                                       │
│     └─► 场景恢复 ──► @SceneStorage                         │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 实际示例：综合应用

// 数据模型
@Observable
class AppModel {
    var user = User()
    var settings = Settings()
    var cart = Cart()
    
    struct User {
        var name = ""
        var isLoggedIn = false
    }
    
    struct Settings {
        var isDarkMode = false
        var fontSize: Double = 16
    }
    
    struct Cart {
        var items: [String] = []
        var total: Double = 0
    }
}

// 根视图
struct ComprehensiveDemo: View {
    @State private var appModel = AppModel()
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("首页", systemImage: "house") }
            
            CartView()
                .tabItem { Label("购物车", systemImage: "cart") }
            
            SettingsViewComprehensive()
                .tabItem { Label("设置", systemImage: "gear") }
        }
        .environment(appModel)
    }
}

// 首页
struct HomeView: View {
    @Environment(AppModel.self) var appModel
    
    var body: some View {
        NavigationView {
            VStack {
                if appModel.user.isLoggedIn {
                    Text("欢迎, \(appModel.user.name)")
                } else {
                    LoginView()
                }
            }
            .navigationTitle("首页")
        }
    }
}

// 登录视图
struct LoginView: View {
    @Environment(AppModel.self) var appModel
    @State private var username = ""
    @FocusState private var focusedField: Field?
    
    enum Field { case username }
    
    var body: some View {
        VStack {
            TextField("用户名", text: $username)
                .textFieldStyle(.roundedBorder)
                .focused($focusedField, equals: .username)
            
            Button("登录") {
                appModel.user.name = username
                appModel.user.isLoggedIn = true
            }
            .disabled(username.isEmpty)
        }
        .padding()
        .onAppear { focusedField = .username }
    }
}

// 购物车视图
struct CartView: View {
    @Environment(AppModel.self) var appModel
    @GestureState private var offset: CGSize = .zero
    
    var body: some View {
        NavigationView {
            List {
                ForEach(appModel.cart.items, id: \.self) { item in
                    Text(item)
                }
            }
            .navigationTitle("购物车")
            .overlay {
                if appModel.cart.items.isEmpty {
                    Text("购物车是空的")
                        .foregroundColor(.gray)
                }
            }
        }
    }
}

// 设置视图
struct SettingsViewComprehensive: View {
    @Environment(AppModel.self) var appModel
    @AppStorage("notifications") private var notifications = true
    @AppStorage("language") private var language = "zh-Hans"
    
    var body: some View {
        NavigationView {
            Form {
                Section("外观") {
                    Toggle("深色模式", isOn: Bindable(appModel).settings.isDarkMode)
                    
                    Stepper(
                        "字体大小: \(Int(appModel.settings.fontSize))",
                        value: Bindable(appModel).settings.fontSize,
                        in: 12...24
                    )
                }
                
                Section("通知") {
                    Toggle("推送通知", isOn: $notifications)
                }
                
                Section("语言") {
                    Picker("语言", selection: $language) {
                        Text("中文").tag("zh-Hans")
                        Text("English").tag("en")
                    }
                }
            }
            .navigationTitle("设置")
        }
    }
}

// MARK: - 常见模式

/*
┌─────────────────────────────────────────────────────────────┐
│ 📋 常见使用模式                                              │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 模式1：父子组件通信                                          │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct Parent: View {                                   │ │
│ │     @State private var text = ""                        │ │
│ │     var body: some View {                               │ │
│ │         Child(text: $text)                              │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ │ struct Child: View {                                    │ │
│ │     @Binding var text: String                           │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 模式2：全局状态共享（iOS 17+）                              │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ @Observable class AppState { ... }                      │ │
│ │                                                         │ │
│ │ @main struct App: App {                                 │ │
│ │     @State private var state = AppState()               │ │
│ │     var body: some Scene {                              │ │
│ │         WindowGroup {                                   │ │
│ │             ContentView()                               │ │
│ │                 .environment(state)                      │ │
│ │         }                                               │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 模式3：用户偏好持久化                                        │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct SettingsView: View {                             │ │
│ │     @AppStorage("darkMode") var darkMode = false        │ │
│ │     @AppStorage("fontSize") var fontSize = 16           │ │
│ │     var body: some View {                               │ │
│ │         Toggle("深色模式", isOn: $darkMode)              │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 模式4：表单焦点管理                                          │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct FormView: View {                                 │ │
│ │     enum Field { case name, email, phone }              │ │
│ │     @FocusState var focused: Field?                     │ │
│ │     var body: some View {                               │ │
│ │         TextField("姓名", text: $name)                  │ │
│ │             .focused($focused, equals: .name)           │ │
│ │         TextField("邮箱", text: $email)                 │ │
│ │             .focused($focused, equals: .email)          │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 最佳实践

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ 最佳实践                                                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. @State 应该是 private                                    │
│    ✅ @State private var count = 0                          │
│    ❌ @State var count = 0                                  │
│                                                             │
│ 2. 使用 iOS 17+ @Observable 替代 ObservableObject           │
│    ✅ @Observable class ViewModel { ... }                   │
│    ❌ class ViewModel: ObservableObject { ... }             │
│                                                             │
│ 3. 不要过度使用 @EnvironmentObject                           │
│    只在真正需要跨层级共享时使用                             │
│                                                             │
│ 4. 预览中要提供必要的环境对象                                │
│    #Preview {                                               │
│        MyView()                                             │
│            .environmentObject(AppState())                   │
│    }                                                        │
│                                                             │
│ 5. 敏感数据不要用 @AppStorage                                │
│    ✅ 使用 Keychain                                         │
│    ❌ @AppStorage("password") var password                  │
│                                                             │
│ 6. 手势状态用 @GestureState，最终状态用 @State               │
│                                                             │
│ 7. @FocusState 配合枚举管理多个焦点                          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ 核心要点总结                                              │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 状态管理三原则：                                            │
│ 1. 单一数据源：状态应该有一个明确的所有者                   │
│ 2. 状态下沉：状态应该在需要它的最低层级持有                 │
│ 3. 单向数据流：数据向下传递，事件向上传递                   │
│                                                             │
│ 选择指南：                                                  │
│ • 本地临时状态 → @State                                     │
│ • 共享状态（iOS 17+）→ @Observable + @Environment           │
│ • 共享状态（iOS 13-16）→ @StateObject + @ObservedObject     │
│ • 用户偏好 → @AppStorage                                    │
│ • 焦点管理 → @FocusState                                    │
│ • 手势状态 → @GestureState                                  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/
