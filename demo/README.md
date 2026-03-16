# Swift 6.0 代码示例集合

本目录包含 Swift 6.0 所有语言特性的代码示例，每个示例都标注了特性引入的版本。

## 📁 目录结构

```
demo/
├── 01-基础语法/
│   ├── 01-变量和常量.swift          # let/var、类型注解、命名规则
│   ├── 02-类型安全与推断.swift       # 类型推断、数值转换、128位整数
│   └── 03-数值字面量.swift           # 进制、浮点、分隔符
│
├── 02-数据类型/
│   ├── 01-字符串基础.swift          # 字符串创建、插值、多行字符串
│   ├── 02-字符串操作.swift          # 索引、切片、正则表达式
│   ├── 03-数组.swift                # 数组操作、高阶函数
│   ├── 04-字典.swift                # 字典操作、分组、合并
│   └── 05-集合.swift                # 集合操作、交并差
│
├── 03-控制流/
│   ├── 01-条件语句.swift            # if/guard/switch、if表达式
│   ├── 02-循环语句.swift            # for-in/while/repeat-while
│   └── 03-控制转移.swift            # break/continue/defer
│
├── 04-函数/
│   ├── 01-函数基础.swift            # 参数、返回值、inout
│   └── 02-函数类型.swift            # 函数作为值、嵌套函数
│
├── 05-闭包/
│   ├── 01-闭包表达式.swift          # 闭包语法、尾随闭包、捕获
│   └── 02-闭包高级特性.swift        # 循环引用、多尾随闭包
│
├── 06-枚举/
│   ├── 01-枚举基础.swift            # 枚举语法、关联值、原始值
│   └── 02-枚举高级特性.swift        # 协议、错误处理、Result
│
├── 07-结构体和类/
│   ├── 01-结构体.swift              # 值类型、属性、方法
│   ├── 02-类.swift                  # 引用类型、继承、析构
│   └── 03-结构体vs类.swift          # 选择指南、写时复制
│
├── 16-并发/
│   ├── 01-async-await.swift         # async/await、Task、Actor基础
│   ├── 02-Actor.swift               # Actor隔离、Sendable
│   └── 03-TaskGroup.swift           # 任务组、并行执行
│
├── 20-协议/
│   ├── 01-协议基础.swift            # 属性/方法要求、委托模式
│   └── 02-协议高级特性.swift        # 关联类型、不透明类型
│
├── 21-泛型/
│   └── 01-泛型基础.swift            # 泛型函数/类型、约束
│
└── 27-Swift6新特性/
    └── 01-Swift6新特性概览.swift     # Swift 6.0 所有新特性
```

## 🆕 Swift 6.0 主要新特性

### 1. 完整并发数据竞争安全
- 默认启用严格并发检查
- 编译时检测数据竞争

### 2. Typed Throws (类型化错误)
```swift
func fetchData() throws(NetworkError) -> String
```

### 3. 128位整数支持
```swift
let large: Int128 = 170141183460469231731687303715884105727
```

### 4. consuming/borrowing 参数
```swift
func useResource(_ r: consuming Resource)
func printData(_ data: borrowing [UInt8])
```

### 5. Noncopyable 类型
```swift
struct FileHandle: ~Copyable { ... }
```

### 6. if/switch 表达式
```swift
let status = if isActive { "active" } else { "inactive" }
```

### 7. 参数包 (Parameter Packs)
```swift
func makeTuple<each T>(_ values: repeat each T) -> (repeat each T)
```

### 8. 宏 (Macros)
编译时代码生成

## 📚 版本历史速查

| 版本 | 主要特性 |
|------|---------|
| Swift 1.0 | 基础语法、枚举、结构体、类、协议 |
| Swift 2.0 | guard、defer、协议扩展、错误处理 |
| Swift 3.0 | API 设计指南、移除 ++/-- |
| Swift 4.0 | Codable、多行字符串、字典增强 |
| Swift 4.2 | CaseIterable、动态成员查找 |
| Swift 5.0 | Raw 字符串、Result 类型 |
| Swift 5.1 | Opaque Types (some)、属性包装器 |
| Swift 5.5 | async/await、Actor、结构化并发 |
| Swift 5.7 | 正则表达式、if let 简化 |
| Swift 5.9 | 宏、参数包、consuming |
| Swift 6.0 | 完整并发安全、Typed Throws、Int128 |

## 🚀 使用方法

1. 在 Xcode 中打开任意 `.swift` 文件
2. 查看注释了解特性版本
3. 运行代码验证行为

## 📖 参考资料

- [Swift.org 官方文档](https://swift.org/documentation/)
- [The Swift Programming Language](https://docs.swift.org/swift-book/)
- [Swift Evolution](https://github.com/apple/swift-evolution)

---
Created with ❤️ for Swift learners
