// MARK: - @FocusState 属性包装器
// 用于管理视图的焦点状态（如文本框聚焦）
// iOS 15+ / macOS 12+ 可用

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 @FocusState 知识点                                        │
├─────────────────────────────────────────────────────────────┤
│ 定义：@FocusState 用于控制和管理视图的焦点状态               │
│                                                             │
│ 特点：                                                      │
│ 1. 响应式：焦点变化时自动更新                                │
│ 2. 双向绑定：可以读取和设置焦点                              │
│ 3. 类型安全：支持 Bool 或枚举类型                            │
│ 4. 配合 .focused() 修饰符使用                               │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 基础示例：单个焦点

struct FocusStateBasicDemo: View {
    @FocusState private var isInputFocused: Bool
    @State private var text = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("焦点状态: \(isInputFocused ? "聚焦中" : "未聚焦")")
                .font(.headline)
            
            TextField("输入内容", text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
                // 绑定焦点状态
                .focused($isInputFocused)
            
            HStack {
                Button("获取焦点") {
                    isInputFocused = true
                }
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(8)
                
                Button("失去焦点") {
                    isInputFocused = false
                }
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
        }
        .padding()
    }
}

// MARK: - 枚举类型：多个焦点

struct FocusStateEnumDemo: View {
    enum Field {
        case username
        case password
        case email
        case phone
    }
    
    @FocusState private var focusedField: Field?
    @State private var username = ""
    @State private var password = ""
    @State private var email = ""
    @State private var phone = ""
    
    var body: some View {
        Form {
            Section("注册信息") {
                TextField("用户名", text: $username)
                    .focused($focusedField, equals: .username)
                    .submitLabel(.next)
                
                SecureField("密码", text: $password)
                    .focused($focusedField, equals: .password)
                    .submitLabel(.next)
                
                TextField("邮箱", text: $email)
                    .focused($focusedField, equals: .email)
                    .submitLabel(.next)
                    .keyboardType(.emailAddress)
                
                TextField("手机号", text: $phone)
                    .focused($focusedField, equals: .phone)
                    .keyboardType(.phonePad)
            }
            
            Section {
                Button("提交") {
                    validateAndSubmit()
                }
            }
        }
        .onSubmit {
            switch focusedField {
            case .username:
                focusedField = .password
            case .password:
                focusedField = .email
            case .email:
                focusedField = .phone
            case .phone, .none:
                validateAndSubmit()
            }
        }
        .onAppear {
            focusedField = .username
        }
    }
    
    private func validateAndSubmit() {
        focusedField = nil
        print("提交表单")
    }
}

// MARK: - 动态列表中的焦点管理

struct DynamicFocusDemo: View {
    @State private var items = [
        TodoItem(title: "任务 1"),
        TodoItem(title: "任务 2"),
        TodoItem(title: "任务 3"),
    ]
    
    @FocusState private var focusedItem: UUID?
    
    struct TodoItem: Identifiable {
        let id = UUID()
        var title: String
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach($items) { $item in
                    TextField("任务", text: $item.title)
                        .focused($focusedItem, equals: item.id)
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("待办事项")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("添加") {
                        let newItem = TodoItem(title: "")
                        items.append(newItem)
                        focusedItem = newItem.id
                    }
                }
            }
        }
    }
    
    private func deleteItems(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }
}

// MARK: - 焦点动画

struct FocusAnimationDemo: View {
    @FocusState private var isFocused: Bool
    @State private var text = ""
    
    var body: some View {
        VStack(spacing: 30) {
            Text("搜索")
                .font(.title)
                .opacity(isFocused ? 1 : 0.5)
            
            TextField("输入搜索内容", text: $text)
                .textFieldStyle(.roundedBorder)
                .padding()
                .focused($isFocused)
                .scaleEffect(isFocused ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isFocused)
            
            if isFocused {
                VStack {
                    Text("搜索建议...")
                        .foregroundColor(.gray)
                    
                    Button("清除搜索") {
                        text = ""
                    }
                }
                .transition(.opacity)
            }
        }
        .padding()
        .animation(.default, value: isFocused)
    }
}

// MARK: - 配合视图修饰符

struct FocusModifiersDemo: View {
    @FocusState private var isEditing: Bool
    @State private var text = ""
    
    var body: some View {
        VStack {
            TextField("输入", text: $text)
                .textFieldStyle(.roundedBorder)
                .padding()
                .focused($isEditing)
                // 聚焦时添加边框
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isEditing ? Color.blue : Color.clear, lineWidth: 2)
                )
            
            // 条件显示
            if isEditing {
                HStack {
                    Button("清除") {
                        text = ""
                    }
                    Spacer()
                    Text("\(text.count) 字符")
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)
            }
        }
        .padding()
    }
}

// MARK: - 焦点变化回调

struct FocusChangeDemo: View {
    @FocusState private var focusedField: Field?
    @State private var username = ""
    @State private var lastFocused: String = "无"
    
    enum Field: String {
        case username = "用户名"
        case email = "邮箱"
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("上次聚焦: \(lastFocused)")
                .font(.caption)
            
            TextField("用户名", text: $username)
                .textFieldStyle(.roundedBorder)
                .focused($focusedField, equals: .username)
            
            TextField("邮箱", text: $username)
                .textFieldStyle(.roundedBorder)
                .focused($focusedField, equals: .email)
        }
        .padding()
        // 监听焦点变化
        .onChange(of: focusedField) { newValue in
            if let field = newValue {
                lastFocused = field.rawValue
            } else {
                lastFocused = "无"
            }
        }
    }
}

// MARK: - 实际应用：登录表单

struct LoginFormDemo: View {
    enum Field {
        case username
        case password
    }
    
    @FocusState private var focusedField: Field?
    @State private var username = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("登录")
                    .font(.largeTitle)
                    .bold()
                
                VStack(spacing: 15) {
                    TextField("用户名", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .focused($focusedField, equals: .username)
                        .submitLabel(.next)
                    
                    SecureField("密码", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .focused($focusedField, equals: .password)
                        .submitLabel(.done)
                }
                .padding()
                
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Button(action: login) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("登录")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                .padding(.horizontal)
                .disabled(username.isEmpty || password.isEmpty || isLoading)
                
                Spacer()
            }
            .padding()
            .navigationTitle("欢迎")
            .onSubmit {
                switch focusedField {
                case .username:
                    focusedField = .password
                case .password:
                    login()
                case .none:
                    break
                }
            }
            .onAppear {
                focusedField = .username
            }
        }
    }
    
    private func login() {
        focusedField = nil
        isLoading = true
        errorMessage = nil
        
        // 模拟登录
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isLoading = false
            if username == "admin" && password == "123456" {
                print("登录成功")
            } else {
                errorMessage = "用户名或密码错误"
                focusedField = .username
            }
        }
    }
}

// MARK: - 常见陷阱

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ @FocusState 常见陷阱                                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. 忘记使用 .focused() 修饰符                               │
│    ❌ @FocusState var isFocused: Bool                       │
│       TextField("", text: $text)  // 没有绑定焦点           │
│    ✅ TextField("", text: $text)                            │
│          .focused($isFocused)                               │
│                                                             │
│ 2. 枚举没有遵循 Hashable                                    │
│    ❌ enum Field { case a, b }  // 需要自动遵循             │
│    ✅ enum Field: Hashable { case a, b }                    │
│                                                             │
│ 3. 在视图中设置焦点导致循环                                  │
│    ❌ var body: some View {                                 │
│          isFocused = true  // 导致无限重绘                  │
│          return TextField(...)                             │
│        }                                                   │
│    ✅ 在 .onAppear 或用户操作中设置                         │
│                                                             │
│ 4. 键盘遮挡问题                                             │
│    使用 ScrollView + keyboardDismiss 混合处理              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ @FocusState 要点总结                                      │
├─────────────────────────────────────────────────────────────┤
│ 1. 用于管理视图的焦点状态（iOS 15+）                         │
│ 2. 支持 Bool 或 Hashable 枚举类型                            │
│ 3. 配合 .focused() 修饰符绑定到视图                          │
│ 4. 使用 onSubmit 处理键盘返回键                              │
│ 5. 可以编程方式控制焦点切换                                  │
│ 6. 适合表单、搜索框等需要焦点管理的场景                      │
└─────────────────────────────────────────────────────────────┘
*/
