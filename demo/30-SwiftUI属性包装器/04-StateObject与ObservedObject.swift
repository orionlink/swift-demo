// MARK: - @StateObject 与 @ObservedObject
// 两者都用于在视图中引用 ObservableObject
// 关键区别在于视图对对象的所有权

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 核心区别                                                  │
├─────────────────────────────────────────────────────────────┤
│ @StateObject：                                              │
│ • 视图拥有并管理对象的生命周期                               │
│ • 对象在视图生命周期内只创建一次                             │
│ • 适用于视图自己创建的 ObservableObject                      │
│                                                             │
│ @ObservedObject：                                           │
│ • 视图不拥有对象，只是引用外部传入的对象                     │
│ • 每次视图重建时，引用同一个外部对象                         │
│ • 适用于从外部传入的 ObservableObject                        │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - @StateObject 示例

class CounterModel: ObservableObject {
    @Published var count = 0
    
    init() {
        print("CounterModel 初始化")
    }
    
    deinit {
        print("CounterModel 销毁")
    }
}

struct StateObjectDemo: View {
    @StateObject private var model = CounterModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("计数: \(model.count)")
                .font(.largeTitle)
            
            Button("增加") {
                model.count += 1
            }
            
            NavigationLink("进入子页面") {
                DetailView()
            }
        }
        .padding()
        .onAppear {
            print("StateObjectDemo onAppear")
        }
    }
}

struct DetailView: View {
    var body: some View {
        Text("详情页")
    }
}

// MARK: - 生命周期对比

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 生命周期图解                                              │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ @StateObject:                                               │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ View 生命周期                                        │    │
│ │ ├─ 视图创建 → @StateObject 初始化（仅一次）         │    │
│ │ ├─ 视图重建 → @StateObject 保持同一个实例           │    │
│ │ └─ 视图销毁 → @StateObject 销毁                     │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
│ @ObservedObject:                                            │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ View 生命周期                                        │    │
│ │ ├─ 视图创建 → 引用外部传入的对象                     │    │
│ │ ├─ 视图重建 → 仍引用同一个外部对象                   │    │
│ │ └─ 视图销毁 → 外部对象继续存在（不销毁）            │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 正确使用 @ObservedObject

struct ObservedObjectDemo: View {
    @StateObject private var sharedModel = CounterModel()
    
    var body: some View {
        VStack {
            Text("父视图计数: \(sharedModel.count)")
            
            // 传递给子视图
            ChildView(model: sharedModel)
            
            AnotherChildView(model: sharedModel)
        }
    }
}

struct ChildView: View {
    @ObservedObject var model: CounterModel
    
    var body: some View {
        VStack {
            Text("子视图计数: \(model.count)")
            
            Button("子视图增加") {
                model.count += 1
            }
        }
        .padding()
        .background(Color.gray.opacity(0.2))
    }
}

struct AnotherChildView: View {
    @ObservedObject var model: CounterModel
    
    var body: some View {
        Text("另一个子视图: \(model.count)")
            .padding()
            .background(Color.blue.opacity(0.2))
    }
}

// MARK: - 错误示例

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ 常见错误                                                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 错误1：在子视图中使用 @StateObject 接收外部对象              │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct ParentView: View {                               │ │
│ │     @StateObject var model = CounterModel()             │ │
│ │     var body: some View {                               │ │
│ │         // ❌ 错误：会导致子视图创建新的实例            │ │
│ │         BuggyChildView(model: CounterModel())           │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ │                                                         │ │
│ │ struct BuggyChildView: View {                           │ │
│ │     @StateObject var model: CounterModel  // ❌         │ │
│ │     init(model: CounterModel) {                         │ │
│ │         _model = StateObject(wrappedValue: model)       │ │
│ │     }                                                   │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 问题：每次父视图重建，子视图都会创建新实例，状态丢失！      │
│                                                             │
│ 正确做法：                                                  │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct CorrectChildView: View {                         │ │
│ │     @ObservedObject var model: CounterModel  // ✅      │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 错误2：使用 @ObservedObject 初始化对象                      │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct MyView: View {                                   │ │
│ │     @ObservedObject var model = CounterModel()  // ❌   │ │
│ │     // 每次视图重建都会创建新实例！                     │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
│ 正确做法：                                                  │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ struct MyView: View {                                   │ │
│ │     @StateObject var model = CounterModel()  // ✅      │ │
│ │ }                                                       │ │
│ └─────────────────────────────────────────────────────────┘ │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 实际应用：导航场景

struct NavigationDemo: View {
    @StateObject private var appState = AppState()
    
    var body: some View {
        NavigationView {
            List {
                NavigationLink("个人资料") {
                    ProfileView(appState: appState)
                }
                
                NavigationLink("设置") {
                    SettingsView(appState: appState)
                }
            }
            .navigationTitle("首页")
        }
    }
}

class AppState: ObservableObject {
    @Published var userName = "张三"
    @Published var isDarkMode = false
    @Published var notificationsEnabled = true
}

struct ProfileView: View {
    @ObservedObject var appState: AppState
    
    var body: some View {
        Form {
            Section("个人信息") {
                TextField("用户名", text: $appState.userName)
            }
        }
        .navigationTitle("个人资料")
    }
}

struct SettingsView: View {
    @ObservedObject var appState: AppState
    
    var body: some View {
        Form {
            Toggle("深色模式", isOn: $appState.isDarkMode)
            Toggle("通知", isOn: $appState.notificationsEnabled)
        }
        .navigationTitle("设置")
    }
}

// MARK: - 初始化器注入

struct InjectionDemo: View {
    @StateObject private var viewModel: MyViewModel
    
    init(service: MyService) {
        _viewModel = StateObject(wrappedValue: MyViewModel(service: service))
    }
    
    var body: some View {
        Text("数据: \(viewModel.data)")
    }
}

class MyViewModel: ObservableObject {
    @Published var data = ""
    let service: MyService
    
    init(service: MyService) {
        self.service = service
    }
}

class MyService {}

// MARK: - 选择指南

/*
┌─────────────────────────────────────────────────────────────┐
│ 📋 使用选择指南                                              │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 使用 @StateObject 当：                                      │
│ ✅ 视图自己创建 ObservableObject                             │
│ ✅ 对象应该在视图销毁时一起销毁                              │
│ ✅ 作为数据源，向下传递给子视图                              │
│                                                             │
│ 使用 @ObservedObject 当：                                   │
│ ✅ ObservableObject 从外部传入                               │
│ ✅ 多个视图需要共享同一个对象                                │
│ ✅ 对象的生命周期由外部管理                                  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 @StateObject vs @ObservedObject 对比                      │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ @StateObject     │ @ObservedObject       │
├──────────────────┼──────────────────┼───────────────────────┤
│ 所有权           │ 视图拥有         │ 外部拥有              │
│ 初始化时机       │ 视图首次创建     │ 从外部传入            │
│ 视图重建         │ 保持同一实例     │ 保持同一实例          │
│ 视图销毁         │ 对象销毁         │ 对象继续存在          │
│ 可初始化         │ = Value          │ 不可（必须传入）      │
│ 引用语义         │ 强引用           │ 强引用                │
│ 适用场景         │ 视图内部创建     │ 外部注入              │
└──────────────────┴──────────────────┴───────────────────────┘
*/

// MARK: - iOS 17+ 的替代方案

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 iOS 17+ 推荐使用 @Observable                              │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ @Observable                                                 │
│ class NewCounterModel {                                     │
│     var count = 0  // 不需要 @Published                     │
│ }                                                           │
│                                                             │
│ struct NewView: View {                                      │
│     @State private var model = NewCounterModel()            │
│     // 不需要区分 StateObject/ObservedObject                │
│ }                                                           │
│                                                             │
│ iOS 17+ 统一使用 @State 来持有 @Observable 对象              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ 要点总结                                                  │
├─────────────────────────────────────────────────────────────┤
│ 1. @StateObject：视图拥有对象，生命周期绑定视图              │
│ 2. @ObservedObject：视图引用对象，不管理生命周期             │
│ 3. 自己创建用 @StateObject，外部传入用 @ObservedObject       │
│ 4. 子视图接收父视图的对象时使用 @ObservedObject              │
│ 5. 不要在 @ObservedObject 中直接初始化对象                   │
│ 6. iOS 17+ 可以使用 @Observable 简化代码                     │
└─────────────────────────────────────────────────────────────┘
*/
