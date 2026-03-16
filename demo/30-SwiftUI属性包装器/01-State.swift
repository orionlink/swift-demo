// MARK: - @State 属性包装器
// @State 是 SwiftUI 中最基础的属性包装器
// 用于在视图内部管理可变状态

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 @State 知识点                                             │
├─────────────────────────────────────────────────────────────┤
│ 定义：@State 用于存储视图的私有状态                          │
│                                                             │
│ 特点：                                                      │
│ 1. 值类型（Value Type）：适合存储 Int, String, Bool 等      │
│ 2. 私有性：应该标记为 private，只在当前视图内使用            │
│ 3. 响应式：值改变时自动触发视图重新渲染                      │
│ 4. 存储位置：SwiftUI 内部管理，不在 struct 本身             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 基础示例

struct StateBasicDemo: View {
    @State private var count = 0
    @State private var isOn = false
    @State private var text = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("计数器: \(count)")
                .font(.largeTitle)
            
            HStack {
                Button("-") { count -= 1 }
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                
                Button("+") { count += 1 }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            Toggle("开关", isOn: $isOn)
                .padding()
            
            if isOn {
                Text("开关已打开！")
                    .foregroundColor(.green)
            }
            
            TextField("输入文字", text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            Text("你输入的是: \(text)")
        }
        .padding()
    }
}

// MARK: - @State 的工作原理

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 @State 工作原理                                           │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ ┌─────────────┐    修改值    ┌─────────────┐               │
│ │   @State    │ ──────────→ │ SwiftUI     │               │
│ │   变量      │              │ 内部存储    │               │
│ └─────────────┘              └──────┬──────┘               │
│       ↑                             │                       │
│       │                             │ 触发重绘              │
│       │                             ↓                       │
│ ┌─────────────┐              ┌─────────────┐               │
│ │   View      │ ←─────────── │   body      │               │
│ │   重新渲染  │   读取新值   │   重新计算  │               │
│ └─────────────┘              └─────────────┘               │
│                                                             │
│ ⚠️ 注意：struct 是值类型，每次渲染都会创建新实例            │
│    @State 的值存在外部，不会因为重建而丢失                  │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - @State 存储复杂类型

struct StateComplexDemo: View {
    @State private var user = User(name: "张三", age: 25)
    
    var body: some View {
        VStack {
            Text("姓名: \(user.name)")
            Text("年龄: \(user.age)")
            
            Button("长一岁") {
                user.age += 1
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
        }
    }
}

struct User {
    var name: String
    var age: Int
}

// MARK: - 常见陷阱

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ @State 常见陷阱                                           │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. 不要在视图中直接赋值初始化                               │
│    ❌ @State var count: Int = someFunction() // 每次都调用  │
│    ✅ @State var count = 0  // 只在首次初始化              │
│                                                             │
│ 2. 不要用于引用类型（class）                                │
│    ❌ @State var obj = MyClass()                           │
│    ✅ 使用 @StateObject 或 @ObservedObject                 │
│                                                             │
│ 3. 不要在 body 中修改 @State                                │
│    ❌ var body: some View {                                │
│           count += 1  // 会导致无限循环！                   │
│           return Text("...")                               │
│        }                                                   │
│                                                             │
│ 4. 不要从外部访问 @State 属性                               │
│    @State 应该是 private                                    │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - $ 符号语法（绑定投影）

struct BindingProjectionDemo: View {
    @State private var name = ""
    
    var body: some View {
        VStack {
            TextField("输入名字", text: $name)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            Text("名字: \(name)")
            
            // $name 创建 Binding<String>
            // 允许子视图双向绑定这个值
            NameDisplay(name: $name)
        }
    }
}

struct NameDisplay: View {
    @Binding var name: String
    
    var body: some View {
        VStack {
            Text("当前名字: \(name)")
            
            Button("清空") {
                name = ""
            }
        }
    }
}

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 $ 符号详解                                                │
├─────────────────────────────────────────────────────────────┤
│ @State var name = "张三"                                    │
│                                                             │
│ 访问方式：                                                  │
│ • name      → String        (读取值)                       │
│ • $name     → Binding<String> (创建绑定)                   │
│ • _name     → State<String> (包装器本身)                   │
│                                                             │
│ 使用场景：                                                  │
│ • TextField(text: $name)     传递绑定给控件                │
│ • 子视图(@Binding var name)  双向数据流                    │
│ • Toggle(isOn: $isOn)        开关绑定                      │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - @State 的生命周期

struct StateLifecycleDemo: View {
    @State private var count = 0
    
    var body: some View {
        VStack {
            Text("计数: \(count)")
            
            Button("增加") {
                count += 1
            }
            
            Text("""
                @State 生命周期：
                1. 视图首次出现时初始化
                2. 视图存在期间保持值
                3. 视图从视图层级移除时销毁
                """)
                .font(.caption)
                .padding()
        }
    }
}

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 @State vs 普通属性对比                                    │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ @State           │ 普通属性 (let/var)    │
├──────────────────┼──────────────────┼───────────────────────┤
│ 可变性           │ 可变             │ let 不可变            │
│ 触发更新         │ 自动触发         │ 不触发                │
│ 存储位置         │ SwiftUI 管理     │ struct 内部           │
│ 跨视图共享       │ 不支持           │ 通过参数传递          │
│ 生命周期         │ 跟随视图         │ 跟随 struct 实例      │
│ 使用场景         │ 本地可变状态     │ 不可变配置/传入数据   │
└──────────────────┴──────────────────┴───────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ @State 要点总结                                           │
├─────────────────────────────────────────────────────────────┤
│ 1. 用于视图内部的可变值类型状态                              │
│ 2. 应该标记为 private，只在当前视图使用                      │
│ 3. 值改变时自动触发视图重新渲染                              │
│ 4. 使用 $ 符号创建 Binding 传递给子视图                      │
│ 5. 不要用于引用类型，使用 @StateObject 代替                  │
│ 6. 不要在 body 中修改，会导致无限循环                        │
└─────────────────────────────────────────────────────────────┘
*/
