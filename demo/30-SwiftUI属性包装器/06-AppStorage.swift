// MARK: - @AppStorage 属性包装器
// 用于将数据持久化存储到 UserDefaults
// 数据会在应用启动后保持

import SwiftUI

/*
┌─────────────────────────────────────────────────────────────┐
│ 📚 @AppStorage 知识点                                        │
├─────────────────────────────────────────────────────────────┤
│ 定义：@AppStorage 是 UserDefaults 的 SwiftUI 封装            │
│                                                             │
│ 特点：                                                      │
│ 1. 持久化：数据保存到磁盘，应用重启后保持                    │
│ 2. 响应式：值改变时自动触发视图更新                          │
│ 3. 轻量级：适合存储简单的用户偏好设置                        │
│ 4. 自动同步：多个视图中的同 key 自动同步                     │
│                                                             │
│ 限制：                                                      │
│ • 只支持 PropertyList 类型：Int, Double, String, Bool,      │
│   Data, Date, URL, Array, Dictionary                        │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 基础示例

struct AppStorageDemo: View {
    @AppStorage("username") private var username = ""
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("launchCount") private var launchCount = 0
    @AppStorage("fontSize") private var fontSize: Double = 16
    
    var body: some View {
        VStack(spacing: 20) {
            Text("用户设置")
                .font(.largeTitle)
            
            TextField("用户名", text: $username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            Toggle("深色模式", isOn: $isDarkMode)
                .padding()
            
            Stepper("字体大小: \(Int(fontSize))", value: $fontSize, in: 12...24)
                .padding()
            
            Text("应用启动次数: \(launchCount)")
                .font(.caption)
        }
        .padding()
        .onAppear {
            launchCount += 1
        }
    }
}

// MARK: - 支持的类型

struct AppStorageTypes: View {
    // 基本类型
    @AppStorage("intValue") private var intValue = 0
    @AppStorage("doubleValue") private var doubleValue = 0.0
    @AppStorage("stringValue") private var stringValue = ""
    @AppStorage("boolValue") private var boolValue = false
    
    // 可选类型
    @AppStorage("optionalString") private var optionalString: String?
    
    // 枚举（需要 RawRepresentable）
    @AppStorage("selectedTab") private var selectedTab = Tab.home
    
    enum Tab: String, CaseIterable {
        case home = "首页"
        case search = "搜索"
        case profile = "我的"
    }
    
    // 日期
    @AppStorage("lastOpenDate") private var lastOpenDate = Date()
    
    // URL
    @AppStorage("savedURL") private var savedURL: URL?
    
    var body: some View {
        Form {
            Section("基本类型") {
                Stepper("Int: \(intValue)", value: $intValue)
                Stepper("Double: \(doubleValue)", value: $doubleValue, step: 0.5)
                TextField("String", text: $stringValue)
                Toggle("Bool", isOn: $boolValue)
            }
            
            Section("枚举") {
                Picker("选中标签", selection: $selectedTab) {
                    ForEach(Tab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
            }
            
            Section("日期") {
                DatePicker("上次打开", selection: $lastOpenDate)
                Text("上次打开: \(lastOpenDate.formatted())")
            }
        }
    }
}

// MARK: - 存储复杂数据（Codable）

// 需要手动处理 Codable 类型的编解码
struct AppStorageCodableDemo: View {
    @AppStorage("userProfile") private var userProfileData: Data?
    
    var userProfile: UserProfile? {
        get {
            guard let data = userProfileData else { return nil }
            return try? JSONDecoder().decode(UserProfile.self, from: data)
        }
        set {
            guard let profile = newValue else {
                userProfileData = nil
                return
            }
            userProfileData = try? JSONEncoder().encode(profile)
        }
    }
    
    struct UserProfile: Codable {
        var name: String
        var age: Int
        var email: String
    }
    
    var body: some View {
        VStack {
            if let profile = userProfile {
                Text("姓名: \(profile.name)")
                Text("年龄: \(profile.age)")
            } else {
                Text("未设置")
            }
            
            Button("设置用户") {
                let newProfile = UserProfile(name: "张三", age: 25, email: "test@test.com")
                userProfile = newProfile
            }
        }
    }
}

// MARK: - 使用自定义 UserDefaults

struct CustomDefaultsDemo: View {
    // 使用自定义的 UserDefaults suite
    @AppStorage("customKey", store: UserDefaults(suiteName: "group.com.example.app"))
    private var customValue = "默认值"
    
    var body: some View {
        Text("自定义存储: \(customValue)")
    }
}

// MARK: - 实际应用：设置页面

struct SettingsDemo: View {
    @AppStorage("notifications_enabled") private var notificationsEnabled = true
    @AppStorage("sound_enabled") private var soundEnabled = true
    @AppStorage("haptic_enabled") private var hapticEnabled = true
    @AppStorage("language") private var language = "zh-Hans"
    @AppStorage("auto_play_video") private var autoPlayVideo = false
    @AppStorage("image_quality") private var imageQuality = ImageQuality.high
    
    enum ImageQuality: String, CaseIterable {
        case low = "低"
        case medium = "中"
        case high = "高"
        case original = "原图"
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("通知") {
                    Toggle("推送通知", isOn: $notificationsEnabled)
                    Toggle("声音", isOn: $soundEnabled)
                    Toggle("触觉反馈", isOn: $hapticEnabled)
                }
                
                Section("通用") {
                    Picker("语言", selection: $language) {
                        Text("中文").tag("zh-Hans")
                        Text("English").tag("en")
                        Text("日本語").tag("ja")
                    }
                    
                    Toggle("自动播放视频", isOn: $autoPlayVideo)
                    
                    Picker("图片质量", selection: $imageQuality) {
                        ForEach(ImageQuality.allCases, id: \.self) { quality in
                            Text(quality.rawValue).tag(quality)
                        }
                    }
                }
            }
            .navigationTitle("设置")
        }
    }
}

// MARK: - 数据同步

/*
┌─────────────────────────────────────────────────────────────┐
│ 💡 @AppStorage 数据同步原理                                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 视图 A                      视图 B                          │
│ @AppStorage("key")         @AppStorage("key")               │
│      │                          │                          │
│      │    修改值触发更新        │                          │
│      │ ───────────────────────►│                          │
│      │                          │                          │
│      ▼                          ▼                          │
│ ┌────────────────────────────────────────┐                │
│ │           UserDefaults                 │                │
│ │           (共享存储)                   │                │
│ └────────────────────────────────────────┘                │
│                                                             │
│ 同一个 key 在不同视图中会自动保持同步                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 常见陷阱

/*
┌─────────────────────────────────────────────────────────────┐
│ ⚠️ @AppStorage 常见陷阱                                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ 1. 不要存储敏感数据                                         │
│    ❌ @AppStorage("password") var password = ""            │
│    // UserDefaults 不加密，可能被读取                       │
│    ✅ 使用 Keychain 存储密码等敏感信息                      │
│                                                             │
│ 2. 不要存储大量数据                                         │
│    ❌ @AppStorage("cache") var cache: Data?                │
│    // UserDefaults 适合小数据，大量数据用文件/数据库        │
│                                                             │
│ 3. 注意数据类型一致性                                       │
│    ❌ 先存储 Int，后来读取为 String 会出错                  │
│    ✅ 确保类型固定，或使用可选类型处理                      │
│                                                             │
│ 4. App Groups 共享数据                                      │
│    // 在主 App 和 Extension 之间共享                        │
│    @AppStorage("shared", store: UserDefaults(              │
│        suiteName: "group.com.example.app"                  │
│    ))                                                      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
*/

// MARK: - 与 @State 的区别

/*
┌─────────────────────────────────────────────────────────────┐
│ 🔍 @AppStorage vs @State 对比                                │
├──────────────────┬──────────────────┬───────────────────────┤
│ 特性             │ @State           │ @AppStorage           │
├──────────────────┼──────────────────┼───────────────────────┤
│ 持久化           │ 否               │ 是（UserDefaults）    │
│ 应用重启         │ 数据丢失         │ 数据保留              │
│ 跨视图共享       │ 需要传递         │ 相同 key 自动共享     │
│ 存储位置         │ 内存             │ 磁盘                  │
│ 数据类型         │ 任意             │ PropertyList 类型     │
│ 主要用途         │ 临时 UI 状态     │ 用户偏好设置          │
└──────────────────┴──────────────────┴───────────────────────┘
*/

/*
┌─────────────────────────────────────────────────────────────┐
│ ✅ @AppStorage 要点总结                                      │
├─────────────────────────────────────────────────────────────┤
│ 1. 用于持久化存储简单的用户偏好设置                          │
│ 2. 数据保存在 UserDefaults 中，应用重启后保留                │
│ 3. 支持基本类型和 RawRepresentable 枚举                      │
│ 4. 相同 key 在不同视图中自动同步                             │
│ 5. 不要存储敏感数据和大量数据                                │
│ 6. Codable 类型需要手动编解码                                │
└─────────────────────────────────────────────────────────────┘
*/
