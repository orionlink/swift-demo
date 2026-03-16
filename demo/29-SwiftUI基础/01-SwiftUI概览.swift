// MARK: - SwiftUI 概览
// SwiftUI 是 Apple 在 2019 年推出的声明式 UI 框架
// 使用 Swift 语言构建跨平台应用（iOS、macOS、watchOS、tvOS、visionOS）

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 SwiftUI 核心概念                                          │
├─────────────────────────────────────────────────────────────┤
│ 1. 声明式语法：描述 UI 应该是什么样，而不是如何构建         │
│ 2. 状态驱动：UI 是状态的函数，状态变化自动更新 UI           │
│ 3. 组件化：View 是小型、可组合的组件                        │
│ 4. 跨平台：一套代码，多平台运行                              │
│ 5. 实时预览：Xcode Canvas 实时预览                          │
└─────────────────────────────────────────────────────────────┘
*/

import SwiftUI

// MARK: - 基本视图结构

struct ContentView: View {
    var body: some View {
        VStack {
            Text("Hello, SwiftUI!")
                .font(.largeTitle)
                .foregroundColor(.blue)
            
            Image(systemName: "star.fill")
                .foregroundColor(.yellow)
                .font(.system(size: 50))
            
            Button("点击我") {
                print("按钮被点击")
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding()
    }
}

// MARK: - 视图修饰符链式调用

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 修饰符链式调用                                            │
├─────────────────────────────────────────────────────────────┤
│ SwiftUI 使用链式调用来配置视图：                             │
│                                                             │
│ Text("Hello")                                               │
│     .font(.title)          // 设置字体                      │
│     .foregroundColor(.blue) // 设置颜色                     │
│     .padding()             // 添加内边距                    │
│                                                             │
│ ⚠️ 注意：每个修饰符返回一个新的视图，                        │
│    不是修改原视图！                                          │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 常用布局容器

struct LayoutDemo: View {
    var body: some View {
        // VStack: 垂直排列
        VStack(alignment: .leading, spacing: 10) {
            Text("VStack")
            Text("垂直排列")
        }
        
        // HStack: 水平排列
        HStack(alignment: .center, spacing: 10) {
            Text("HStack")
            Text("水平排列")
        }
        
        // ZStack: 层叠排列
        ZStack {
            Color.blue
            Text("ZStack 层叠")
        }
        
        // List: 列表
        List {
            Text("Item 1")
            Text("Item 2")
            Text("Item 3")
        }
        
        // ScrollView: 滚动视图
        ScrollView {
            VStack {
                ForEach(0..<100) { index in
                    Text("Row \(index)")
                }
            }
        }
    }
}

// MARK: - 条件视图

struct ConditionalView: View {
    var isLoggedIn = false
    var hasNotifications = true
    
    var body: some View {
        VStack {
            if isLoggedIn {
                Text("欢迎回来！")
            } else {
                Text("请登录")
            }
            
            Text("消息")
            if hasNotifications {
                Circle()
                    .fill(Color.red)
                    .frame(width: 10, height: 10)
            }
        }
    }
}

// MARK: - 循环视图

struct LoopView: View {
    let items = ["Apple", "Banana", "Orange"]
    
    var body: some View {
        VStack {
            ForEach(items, id: \.self) { item in
                Text(item)
            }
            
            ForEach(0..<5) { index in
                Text("第 \(index) 项")
            }
        }
    }
}

// MARK: - 视图组合

struct CardView: View {
    let title: String
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - 自定义修饰符

struct PrimaryButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .background(Color.blue)
            .cornerRadius(10)
    }
}

extension View {
    func primaryButtonStyle() -> some View {
        modifier(PrimaryButton())
    }
}

// 使用：Button("保存") { }.primaryButtonStyle()

/*
┌─────────────────────────────────────────────────────────────┐
│ 📝 SwiftUI vs UIKit 对比                                     │
├──────────────┬──────────────────┬───────────────────────────┤
│ 特性         │ SwiftUI          │ UIKit                     │
├──────────────┼──────────────────┼───────────────────────────┤
│ 范式         │ 声明式           │ 命令式                    │
│ 状态管理     │ 自动更新         │ 手动更新                  │
│ 代码量       │ 较少             │ 较多                      │
│ 学习曲线     │ 相对平缓         │ 较陡峭                    │
│ 跨平台       │ 支持             │ 不支持                    │
│ 预览         │ 实时预览         │ 需要运行                  │
│ 兼容性       │ iOS 13+          │ 所有版本                  │
└──────────────┴──────────────────┴───────────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ 要点总结                                                  │
├─────────────────────────────────────────────────────────────┤
│ 1. SwiftUI 是声明式框架，描述 UI 而非构建过程               │
│ 2. View 是值类型（struct），不可变                          │
│ 3. 修饰符返回新视图，形成视图树                              │
│ 4. 使用 VStack、HStack、ZStack 进行布局                     │
│ 5. 状态驱动 UI 更新，使用属性包装器管理状态                  │
└─────────────────────────────────────────────────────────────┘
*/
