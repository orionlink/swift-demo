// MARK: - @EnvironmentObject 与 @Environment
// 用于在视图层级中共享数据，无需逐层传递

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 概念对比                                                  │
├─────────────────────────────────────────────────────────────┤
│ @EnvironmentObject：                                        │
│ • 在整个视图层级中共享 ObservableObject                      │
│ • 子视图自动获取，无需显式传递                               │
│ • 必须在某个祖先视图中注入                                   │
│                                                             │
│ @Environment：                                              │
│ • 读取系统或自定义的环境值                                   │
│ • 包括系统值（颜色方案、字体、区域设置等）                   │
│ • 也可以存储自定义环境值                                     │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - @EnvironmentObject 基础示例

class AppState: ObservableObject {
    @Published var isLoggedIn = false
    @Published var userName = "游客"
    @Published var theme = Theme.light
    
    enum Theme {
        case light, dark
    }
}

struct EnvironmentObjectDemo: View {
    @StateObject private var appState = AppState()
    
    var body: some View {
        VStack {
            Text("根视图")
            
            // 不需要显式传递 appState
            NavigationView {
                ProfileView()
            }
        }
        // 在这里注入环境对象
        .environmentObject(appState)
    }
}

// 子视图可以直接使用，无需通过参数传递
struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack {
            Text("用户: \(appState.userName)")
            
            if appState.isLoggedIn {
                Button("退出登录") {
                    appState.isLoggedIn = false
                    appState.userName = "游客"
                }
            } else {
                Button("登录") {
                    appState.isLoggedIn = true
                    appState.userName = "张三"
                }
            }
            
            NavigationLink("设置") {
                SettingsView()
            }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Toggle("深色模式", isOn: Binding(
            get: { appState.theme == .dark },
            set: { appState.theme = $0 ? .dark : .light }
        ))
        .padding()
    }
}

// MARK: - @EnvironmentObject 工作原理

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 环境对象数据流                                            │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                    ┌──────────────┐                         │
│                    │  根视图      │                         │
│                    │              │                         │
│                    │ .environment │                         │
│                    │ Object(obj)  │                         │
│                    └──────┬───────┘                         │
│                           │                                 │
│           ┌───────────────┼───────────────┐                │
│           ▼               ▼               ▼                │
│    ┌────────────┐  ┌────────────┐  ┌────────────┐         │
│    │ 子视图 A   │  │ 子视图 B   │  │ 子视图 C   │         │
│    │            │  │            │  │            │         │
│    │ @EnvObject │  │ @EnvObject │  │ (不需要)   │         │
│    └─────┬──────┘  └─────┬──────┘  └────────────┘         │
│          │               │                                 │
│          ▼               ▼                                 │
│    ┌────────────┐  ┌────────────┐                          │
│    │ 孙视图 A1  │  │ 孙视图 B1  │                          │
│    │ @EnvObject │  │ @EnvObject │                          │
│    └────────────┘  └────────────┘                          │
│                                                             │
│    所有视图都访问同一个 AppState 实例                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - @Environment 系统值

struct EnvironmentSystemValues: View {
    // 读取系统环境值
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.locale) var locale
    @Environment(\.dismiss) var dismiss
    @Environment(\.font) var font
    @Environment(\.layoutDirection) var layoutDirection
    @Environment(\.sizeCategory) var sizeCategory
    
    var body: some View {
        VStack(spacing: 15) {
            Text("系统环境值示例")
                .font(.title)
            
            Text("颜色方案: \(colorScheme == .dark ? "深色" : "浅色")")
            
            Text("语言区域: \(locale.identifier)")
            
            Text("布局方向: \(layoutDirection == .rightToLeft ? "从右到左" : "从左到右")")
            
            Text("字体大小: \(sizeCategory.description)")
            
            Button("返回") {
                dismiss()
            }
        }
        .padding()
    }
}

// MARK: - 常用系统环境值

/*
┌─────────────────────────────────────────────────────────────┐
│ 📋 常用系统环境值                                            │
├─────────────────────────────────────────────────────────────┤
│ @Environment(\.colorScheme)      // 深色/浅色模式           │
│ @Environment(\.dismiss)          // 关闭当前视图            │
│ @Environment(\.presentationMode) // (旧) 演示模式           │
│ @Environment(\.locale)           // 语言区域                │
│ @Environment(\.calendar)         // 日历                    │
│ @Environment(\.timeZone)         // 时区                    │
│ @Environment(\.font)             // 字体                    │
│ @Environment(\.layoutDirection)  // 布局方向                │
│ @Environment(\.sizeCategory)     // 动态字体大小            │
│ @Environment(\.scenePhase)       // 场景状态                │
│ @Environment(\.isSearching)      // 是否正在搜索            │
│ @Environment(\.refresh)          // 下拉刷新                │
│ @Environment(\.editMode)         // 编辑模式                │
│ @Environment(\.horizontalSizeClass) // 水平尺寸类别         │
│ @Environment(\.verticalSizeClass)   // 垂直尺寸类别         │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 自定义环境值

// 1. 定义环境键
struct ThemeColorKey: EnvironmentKey {
    static let defaultValue: Color = .blue
}

struct UserSettingsKey: EnvironmentKey {
    static let defaultValue: UserSettings = UserSettings()
}

struct UserSettings {
    var prefersHaptics: Bool = true
    var animationDuration: Double = 0.3
}

// 2. 扩展 EnvironmentValues
extension EnvironmentValues {
    var themeColor: Color {
        get { self[ThemeColorKey.self] }
        set { self[ThemeColorKey.self] = newValue }
    }
    
    var userSettings: UserSettings {
        get { self[UserSettingsKey.self] }
        set { self[UserSettingsKey.self] = newValue }
    }
}

// 3. 使用自定义环境值
struct CustomEnvironmentDemo: View {
    var body: some View {
        VStack {
            ThemedButton(title: "默认颜色")
            
            ThemedButton(title: "绿色主题")
                .environment(\.themeColor, .green)
            
            ThemedButton(title: "红色主题")
                .environment(\.themeColor, .red)
        }
        .environment(\.userSettings, UserSettings(prefersHaptics: false))
    }
}

struct ThemedButton: View {
    @Environment(\.themeColor) var themeColor
    @Environment(\.userSettings) var settings
    
    let title: String
    
    var body: some View {
        Button(title) {
            if settings.prefersHaptics {
                // 触觉反馈
            }
            print("动画时长: \(settings.animationDuration)")
        }
        .padding()
        .background(themeColor)
        .foregroundColor(.white)
        .cornerRadius(8)
    }
}

// MARK: - 使用 ViewBuilder 扩展

extension View {
    func themed(with color: Color) -> some View {
        self.environment(\.themeColor, color)
    }
}

// MARK: - dismiss 环境值详解

struct DismissDemo: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("首页")
                
                NavigationLink("进入详情") {
                    DetailViewWithDismiss()
                }
            }
        }
    }
}

struct DetailViewWithDismiss: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack {
            Text("详情页")
            
            Button("返回") {
                dismiss()
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            
            // 等效于旧版
            // @Environment(\.presentationMode) var presentationMode
            // presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - 错误处理

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ 常见错误                                                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 错误1：忘记注入 EnvironmentObject                           │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct ParentView: View {                               │ │
│ │     var body: some View {                               │ │
│ │         ChildView()  // ❌ 没有注入                     │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ │                                                         │ │
│ │ struct ChildView: View {                                │ │
│ │     @EnvironmentObject var appState: AppState           │ │
│ │     // 运行时崩溃！Missing environment object           │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 正确做法：                                                  │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct ParentView: View {                               │ │
│ │     @StateObject var appState = AppState()              │ │
│ │     var body: some View {                               │ │
│ │         ChildView()                                     │ │
│ │             .environmentObject(appState)  // ✅         │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 错误2：在预览中忘记注入                                     │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct ChildView_Previews: PreviewProvider {            │ │
│ │     static var previews: some View {                    │ │
│ │         ChildView()  // ❌ 预览会崩溃                   │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 正确做法：                                                  │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct ChildView_Previews: PreviewProvider {            │ │
│ │     static var previews: some View {                    │ │
│ │         ChildView()                                     │ │
│ │             .environmentObject(AppState())  // ✅       │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 多个环境对象

class AuthManager: ObservableObject {
    @Published var isLoggedIn = false
}

class ThemeManager: ObservableObject {
    @Published var isDarkMode = false
}

struct MultipleEnvironmentObjects: View {
    @StateObject private var auth = AuthManager()
    @StateObject private var theme = ThemeManager()
    
    var body: some View {
        ContentView()
            .environmentObject(auth)
            .environmentObject(theme)
    }
}

struct ContentView: View {
    @EnvironmentObject var auth: AuthManager
    @EnvironmentObject var theme: ThemeManager
    
    var body: some View {
        Text("登录: \(auth.isLoggedIn), 深色: \(theme.isDarkMode)")
    }
}

// MARK: - 对比总结

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 @EnvironmentObject vs @Environment 对比                   │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ @EnvironmentObj  │ @Environment          │
├──────────────────┼──────────────────┼───────────────────────┤
│ 数据类型         │ ObservableObject │ 任意类型（KeyPath）   │
│ 注入方式         │ .environmentObj  │ .environment(\.key)   │
│ 响应式更新       │ 是（自动）       │ 值类型不会自动        │
│ 系统值           │ 不支持           │ 支持                  │
│ 必须注入         │ 是               │ 有默认值              │
│ 主要用途         │ 共享复杂状态     │ 配置、系统值          │
└──────────────────┴──────────────────┴───────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ 要点总结                                                  │
├─────────────────────────────────────────────────────────────┤
│ 1. @EnvironmentObject：跨视图层级共享 ObservableObject       │
│ 2. @Environment：读取系统值和自定义环境值                     │
│ 3. 使用 .environmentObject() 注入环境对象                    │
│ 4. 使用 .environment(\.key, value) 设置环境值                │
│ 5. 必须在祖先视图中注入，否则运行时崩溃                      │
│ 6. 预览中也需要注入环境对象                                  │
│ 7. dismiss 是最常用的环境值之一                              │
└─────────────────────────────────────────────────────────────┘
*/
