// MARK: - @Binding 属性包装器
// @Binding 用于在视图之间共享可变状态
// 它不存储数据，而是引用存储在其他地方的数据

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 @Binding 知识点                                           │
├─────────────────────────────────────────────────────────────┤
│ 定义：@Binding 创建对存储在其他地方的数据的引用              │
│                                                             │
│ 特点：                                                      │
│ 1. 引用语义：不拥有数据，只是引用                           │
│ 2. 双向绑定：子视图修改会影响父视图                          │
│ 3. 无默认值：必须从外部传入                                  │
│ 4. 配合使用：通常与 @State、@ObservedObject 配合            │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 基础示例

struct BindingBasicDemo: View {
    @State private var count = 0
    
    var body: some View {
        VStack(spacing: 20) {
            Text("父视图计数: \(count)")
                .font(.title)
            
            Divider()
            
            // 传递 $count 创建绑定
            CounterView(count: $count)
            
            Divider()
            
            // 另一个视图也绑定同一个值
            CounterControls(count: $count)
        }
        .padding()
    }
}

struct CounterView: View {
    @Binding var count: Int
    
    var body: some View {
        VStack {
            Text("子视图计数: \(count)")
            
            Button("子视图增加") {
                count += 1  // 修改会影响父视图！
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
        }
    }
}

struct CounterControls: View {
    @Binding var count: Int
    
    var body: some View {
        HStack {
            Button("重置") { count = 0 }
            Button("翻倍") { count *= 2 }
        }
        .padding()
    }
}

// MARK: - @Binding 的工作原理

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 @Binding 数据流图解                                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────────┐                                        │
│  │  父视图          │                                        │
│  │  @State count   │ ◄──── 数据实际存储在这里               │
│  └────────┬────────┘                                        │
│           │                                                 │
│           │ 传递 $count (Binding<Int>)                      │
│           │                                                 │
│           ▼                                                 │
│  ┌─────────────────┐                                        │
│  │  子视图          │                                        │
│  │  @Binding count │ ◄──── 只是一个引用/指针                │
│  └─────────────────┘                                        │
│                                                             │
│  双向数据流：                                               │
│  • 子视图读取 count → 读取父视图的 @State                   │
│  • 子视图修改 count → 修改父视图的 @State                   │
│  • 父视图 @State 改变 → 子视图自动更新                      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 实际应用：表单组件

struct FormDemo: View {
    @State private var formData = FormData()
    
    var body: some View {
        Form {
            Section("个人信息") {
                FormTextField(
                    title: "姓名",
                    text: $formData.name
                )
                
                FormIntegerField(
                    title: "年龄",
                    value: $formData.age
                )
                
                FormToggle(
                    title: "订阅通知",
                    isOn: $formData.isSubscribed
                )
            }
            
            Section {
                Button("提交") {
                    print("提交数据: \(formData)")
                }
            }
        }
    }
}

struct FormData {
    var name = ""
    var age = 0
    var isSubscribed = false
}

struct FormTextField: View {
    let title: String
    @Binding var text: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            TextField("", text: $text)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct FormIntegerField: View {
    let title: String
    @Binding var value: Int
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text("\(value)")
            
            Stepper("", value: $value)
                .labelsHidden()
        }
    }
}

struct FormToggle: View {
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        Toggle(title, isOn: $isOn)
    }
}

// MARK: - Binding 的创建方式

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 创建 Binding 的多种方式                                   │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. 从 @State 创建（最常见）                                 │
│    @State var name = ""                                     │
│    TextField("", text: $name)                               │
│                                                             │
│ 2. 从 @ObservedObject 的属性创建                            │
│    @ObservedObject var viewModel                            │
│    TextField("", text: $viewModel.name)                     │
│                                                             │
│ 3. 使用 .constant 创建常量绑定                              │
│    TextField("", text: .constant("只读"))                   │
│    // 用于预览或只读场景                                    │
│                                                             │
│ 4. 使用 Binding(get:set:) 自定义                            │
│    Binding(                                                 │
│        get: { self.someValue },                             │
│        set: { self.someValue = $0 }                         │
│    )                                                        │
│                                                             │
│ 5. 从集合元素创建                                           │
│    ForEach(items, id: \.id) { $item in                      │
│        TextField("", text: $item.name)                      │
│    }                                                        │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 自定义 Binding

struct CustomBindingDemo: View {
    @State private var celsius: Double = 0
    
    var fahrenheit: Binding<Double> {
        Binding(
            get: { celsius * 9 / 5 + 32 },
            set: { celsius = ($0 - 32) * 5 / 9 }
        )
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("温度转换器")
                .font(.title)
            
            VStack {
                Text("摄氏度")
                Slider(value: $celsius, in: -100...100)
                Text("\(celsius, specifier: "%.1f")°C")
            }
            
            VStack {
                Text("华氏度")
                Slider(value: fahrenheit, in: -148...212)
                Text("\(fahrenheit.wrappedValue, specifier: "%.1f")°F")
            }
        }
        .padding()
    }
}

// MARK: - Binding 可选值处理

struct OptionalBindingDemo: View {
    @State private var selectedItem: String?
    
    var body: some View {
        VStack {
            if let item = selectedItem {
                Text("选中: \(item)")
            } else {
                Text("未选中")
            }
            
            ItemSelector(selectedItem: $selectedItem)
        }
    }
}

struct ItemSelector: View {
    @Binding var selectedItem: String?
    
    let items = ["苹果", "香蕉", "橙子"]
    
    var body: some View {
        VStack {
            ForEach(items, id: \.self) { item in
                Button(item) {
                    selectedItem = item
                }
            }
            
            Button("清除选择") {
                selectedItem = nil
            }
        }
    }
}

// MARK: - 常见陷阱

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ @Binding 常见陷阱                                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. 忘记使用 $ 符号传递                                      │
│    ❌ ChildView(count: count)  // 传值，不是绑定            │
│    ✅ ChildView(count: $count) // 传绑定                    │
│                                                             │
│ 2. 在预览中使用 @Binding                                    │
│    ❌ struct Preview: View {                                │
│           @Binding var text: String  // 没有初始值！        │
│        }                                                   │
│    ✅ 使用 .constant()                                      │
│       ChildView(text: .constant("预览文本"))                │
│                                                             │
│ 3. 试图给 @Binding 提供默认值                               │
│    ❌ @Binding var count: Int = 0  // 编译错误！            │
│    ✅ @Binding var count: Int      // 必须从外部传入        │
│                                                             │
│ 4. 在初始化器中误用                                         │
│    ❌ init(count: Int) {                                    │
│           _count = State(initialValue: count)  // 错误      │
│        }                                                   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 预览技巧

struct BindingBasicDemo_Previews: PreviewProvider {
    static var previews: some View {
        // 方法1：使用包装视图
        BindingBasicDemo()
        
        // 方法2：对于需要 Binding 的子视图
        CounterView(count: .constant(5))
    }
}

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 @State vs @Binding 对比                                   │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ @State           │ @Binding              │
├──────────────────┼──────────────────┼───────────────────────┤
│ 数据所有权       │ 拥有             │ 不拥有（引用）        │
│ 存储数据         │ 是               │ 否                    │
│ 需要初始值       │ 是               │ 否                    │
│ 数据流向         │ 单视图           │ 跨视图共享            │
│ 修改触发更新     │ 是               │ 是（影响源数据）      │
│ 使用场景         │ 视图私有状态     │ 父子视图数据传递      │
│ 访问方式         │ name / $name     │ name / $name          │
└──────────────────┴──────────────────┴───────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ @Binding 要点总结                                         │
├─────────────────────────────────────────────────────────────┤
│ 1. 用于在视图之间共享可变状态                                │
│ 2. 不存储数据，只是引用其他地方的数据                        │
│ 3. 使用 $ 符号从 @State 创建 Binding                         │
│ 4. 子视图修改会影响父视图的数据                              │
│ 5. 预览时使用 .constant() 提供假数据                         │
│ 6. 可以创建自定义 Binding 实现数据转换                       │
└─────────────────────────────────────────────────────────────┘
*/
