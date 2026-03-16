// MARK: - 可选链
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 可选链 (Optional Chaining)                  │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 可选链是一种在可选值上查询和调用成员的机制                 │
 │ 2. 使用 ? 访问可选值的成员                                   │
 │ 3. 如果值为 nil，整个表达式返回 nil（不会崩溃）               │
 │                                                             │
 │ ⭐️ 核心概念：                                                │
 │ - 可选链是"短路"机制：遇到 nil 立即返回 nil                   │
 │ - 可以链式调用多层：a?.b?.c?.d                               │
 │ - 返回值总是可选类型                                         │
 │                                                             │
 │ ⚠️ 重要事项：                                                │
 │ - 可选链返回的值总是可选类型                                 │
 │ - 即使访问的属性是非可选的，通过可选链访问后也是可选的         │
 │ - 可选链可以用于属性、方法、下标                            │
 │                                                             │
 │ 📝 使用场景：                                                │
 │ - 访问可能为 nil 的嵌套属性                                  │
 │ - 调用可能为 nil 的对象的方法                                │
 │ - 安全地访问层级数据结构                                    │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 可选链基础 - Swift 1.0
// ====================
/*
 💡 核心概念：使用 ? 访问可选值的成员
 - 如果可选值有值，正常访问成员
 - 如果可选值是 nil，表达式返回 nil（不崩溃）
 
 🔍 对比强制解包：
 - john.residence!.numberOfRooms  // 危险：如果 nil 会崩溃
 - john.residence?.numberOfRooms  // 安全：如果 nil 返回 nil
 
 ⚠️ 注意：
 - 可选链返回的 Int? 而不是 Int
 - 需要用可选绑定或 ?? 处理结果
 */
class Person {
    var residence: Residence?
}

class Residence {
    var numberOfRooms = 1  // 非可选属性
}

let john = Person()

// 使用可选链访问 numberOfRooms
// 因为 john.residence 是 nil，所以返回 nil（不会崩溃）
let roomCount = john.residence?.numberOfRooms  // Int? 类型
print("房间数: \(roomCount ?? 0)")  // 0

// 设置 residence
john.residence = Residence()
let newRoomCount = john.residence?.numberOfRooms  // Int? 类型，值为 Optional(1)
print("房间数: \(newRoomCount ?? 0)")  // 1

// ====================
// 可选链访问属性 - Swift 1.0
// ====================
/*
 💡 核心概念：通过可选链访问多层嵌套属性
 - 可以连续使用 ? 进行多层访问
 - 任何一环为 nil 都会导致整个表达式返回 nil
 
 ⚠️ 注意：
 - 即使最终属性是非可选的，通过可选链访问后也是可选的
 - 适合处理复杂的嵌套数据结构
 */
class Address {
    var buildingName: String?
    var buildingNumber: String?
    var street: String?
    
    func buildingIdentifier() -> String? {
        if let buildingNumber = buildingNumber, let street = street {
            return "\(buildingNumber) \(street)"
        } else if buildingName != nil {
            return buildingName
        } else {
            return nil
        }
    }
}

class Residence2 {
    var rooms: [Room] = []
    var numberOfRooms: Int {
        return rooms.count
    }
    var address: Address?
    
    subscript(i: Int) -> Room {
        get {
            return rooms[i]
        }
        set {
            rooms[i] = newValue
        }
    }
    
    func printNumberOfRooms() {
        print("房间数为 \(numberOfRooms)")
    }
}

class Room {
    let name: String
    init(name: String) { self.name = name }
}

class Person2 {
    var residence: Residence2?
}

let jack = Person2()
let someAddress = Address()
someAddress.buildingNumber = "29"
someAddress.street = "High Street"

// 使用可选链设置属性
// 如果 jack.residence 是 nil，赋值会失败（不会报错，但也不会设置成功）
jack.residence?.address = someAddress

// 创建 residence 后才能设置
jack.residence = Residence2()
jack.residence?.address = someAddress

// ====================
// 可选链调用方法 - Swift 1.0
// ====================
/*
 💡 核心概念：通过可选链调用方法
 - 方法的返回值会变成可选类型
 - 即使方法本身不返回值，通过可选链调用也返回 Void?
 
 ⚠️ 注意：
 - 调用成功返回 Optional(Void)
 - 调用失败（对象为 nil）返回 nil
 - 可以用 if 语句判断是否调用成功
 */
if let roomCount = jack.residence?.numberOfRooms {
    print("Jack 的房间数: \(roomCount)")
} else {
    print("无法获取房间数")
}

// 调用无返回值的方法
if jack.residence?.printNumberOfRooms() != nil {
    print("成功打印房间数")
} else {
    print("打印失败")
}

// ====================
// 可选链访问下标 - Swift 1.0
// ====================
/*
 💡 核心概念：通过可选链访问下标
 - 在下标的 [] 前放置 ?
 - 如果可选值为 nil，返回 nil
 
 ⚠️ 语法注意：
 - 正确：array?[index]（? 在 [] 之前）
 - 错误：array[index]?（这是解包数组元素后的可选值）
 
 🔍 区别：
 - array?[index]：array 可能是 nil，先检查 array
 - array[index]?：array 非空，但元素可能是 nil
 */
var rooms = [Room(name: "客厅"), Room(name: "卧室"), Room(name: "厨房")]
jack.residence?.rooms = rooms

// 使用可选链访问下标
if let firstRoom = jack.residence?[0] {
    print("第一个房间: \(firstRoom.name)")
}

// 访问多层可选链
if let building = jack.residence?.address?.buildingIdentifier() {
    print("建筑标识: \(building)")
}

// ====================
// 多层可选链 - Swift 1.0
// ====================
/*
 💡 核心概念：可选链可以多层链接
 - 每一层的返回值都是可选类型
 - 任何一层为 nil 都会"短路"返回 nil
 
 📋 链接规则：
 - 当前层是可选的，用 ? 访问下一层
 - 返回类型会自动包装为可选类型
 
 🔍 示例分析：
 - residence?: Residence? → 可选
 - address?: Address? → 可选
 - street?: String? → 可选
 - 最终类型：String?
 */
if let street = jack.residence?.address?.street {
    print("街道: \(street)")
} else {
    print("无法获取街道信息")
}

// ====================
// 可选链与可选绑定 - Swift 1.0
// ====================
/*
 💡 核心概念：可选链和可选绑定结合使用
 - 使用 if let 或 guard let 解包多层可选值
 - 每个绑定的值在条件中必须都成功解包
 
 ⚠️ 注意：
 - 逗号分隔多个可选绑定
 - 所有绑定成功才执行代码块
 */
func getPersonAddress(_ person: Person2) -> String {
    if let residence = person.residence,
       let address = residence.address,
       let identifier = address.buildingIdentifier() {
        return "地址: \(identifier)"
    }
    return "地址未知"
}

print(getPersonAddress(jack))

// ====================
// 可选链的实际应用 - Swift 1.0
// ====================
/*
 💡 实际应用：处理复杂的嵌套数据结构
 - 用户资料可能不存在
 - 资料中的设置可能不存在
 - 需要安全地访问多层嵌套属性
 */

/// 用户模型
class User {
    var profile: Profile?
    var name: String

    init(name: String) {
        self.name = name
    }
}

class Profile {
    var avatar: String?
    var bio: String?
    var settings: Settings?

    init(avatar: String? = nil, bio: String? = nil) {
        self.avatar = avatar
        self.bio = bio
    }
}

class Settings {
    var notificationsEnabled = true
    var darkMode = false
}

let user = User(name: "张三")

// 多层可选链获取头像
if let avatar = user.profile?.avatar {
    print("头像: \(avatar)")
} else {
    print("无头像")
}

// 设置用户资料
user.profile = Profile(avatar: "avatar.png", bio: "Hello, World!")
user.profile?.settings = Settings()

// 访问多层嵌套的属性
if let notifications = user.profile?.settings?.notificationsEnabled {
    print("通知已\(notifications ? "开启" : "关闭")")
}

// ====================
// 可选链与函数返回值 - Swift 1.0
// ====================
/*
 💡 核心概念：可选链调用方法时的返回值处理
 - 方法的返回值会变成可选类型
 - 可以继续链式调用（如果返回值也是可选类型）
 */
class Document {
    var title: String
    var content: String?

    init(title: String) {
        self.title = title
    }

    func getSummary() -> String? {
        guard let content = content else {
            return nil
        }
        return String(content.prefix(50))
    }
}

class DocumentManager {
    var currentDocument: Document?

    func printSummary() {
        // 可选链调用方法并处理返回值
        if let summary = currentDocument?.getSummary() {
            print("摘要: \(summary)")
        } else {
            print("无法获取摘要")
        }
    }
}

let manager = DocumentManager()
manager.currentDocument = Document(title: "Swift 教程")
manager.currentDocument?.content = "这是一段很长的内容，用于演示可选链调用方法..."
manager.printSummary()

// ====================
// 可选链与可选数组 - Swift 1.0
// ====================
/*
 💡 核心概念：可选链访问可选数组
 - 当数组本身是可选类型时，用可选链安全访问元素
 - 语法：array?[index]（? 在 [] 之前）
 
 ⚠️ 重要局限：可选链只检查数组是否为 nil，不检查越界！
 - array?[index]：只检查 array 是否为 nil
 - 如果 array = []（空数组），访问 [0] 仍会崩溃！
 
 🔍 三种情况：
 1. array = nil        → array?[0] 返回 nil（安全）
 2. array = []         → array?[0] 崩溃！（越界）
 3. array = [item]     → array?[1] 崩溃！（越界）
 */
class Department {
    var name: String
    var employees: [Employee]?  // 可选数组

    init(name: String) {
        self.name = name
    }
}

class Employee {
    var name: String
    var manager: Employee?

    init(name: String) {
        self.name = name
    }
}

let dept = Department(name: "技术部")

// 情况1：employees 为 nil → 安全返回 nil
if let firstEmployee = dept.employees?[0] {
    print("第一个员工: \(firstEmployee.name)")
} else {
    print("employees 为 nil")  // 输出这个
}

// 设置员工后访问
dept.employees = [
    Employee(name: "员工1"),
    Employee(name: "员工2")
]
dept.employees?[0].manager = Employee(name: "经理")

// 情况2：employees 非空，可以安全访问
if let managerName = dept.employees?[0].manager?.name {
    print("员工的经理: \(managerName)")  // 输出：员工的经理: 经理
}

// ⚠️ 危险：空数组或越界仍会崩溃
// dept.employees = []
// dept.employees?[0]  // 崩溃！Index out of range

// ✅ 安全做法：先检查 count
if let employees = dept.employees, !employees.isEmpty {
    let first = employees[0]  // 安全
    print("第一个员工: \(first.name)")
}

// ====================
// 自定义可选下标 - Swift 1.0
// ====================
/*
 💡 核心概念：自定义下标返回可选类型
 - 下标可以返回可选值，提供越界保护
 - 调用时需要用可选链处理
 
 ⚠️ 注意：
 - 这是"下标返回可选值"，不是"可选数组"
 - 标准 Array 不支持下标越界返回 nil
 - 使用 struct 时需要 mutating 修饰修改方法
 */
struct SafeArray<T> {
    var items: [T] = []
    
    subscript(index: Int) -> T? {
        guard index >= 0 && index < items.count else {
            return nil  // 越界返回 nil 而不是崩溃
        }
        return items[index]
    }
    
    mutating func append(_ item: T) {
        items.append(item)
    }
}

var safeArray = SafeArray<String>()
safeArray.append("A")
safeArray.append("B")

// 使用可选链访问，越界时返回 nil
if let item = safeArray[5] {
    print("元素: \(item)")
} else {
    print("越界了")  // 输出：越界了
}

// ====================
// 可选链的安全性 - Swift 1.0
// ====================
/*
 💡 核心概念：可选链提供安全的访问方式
 - 避免"在 nil 上调用方法"导致的运行时崩溃
 - 每一步都是安全的，nil 不会继续传播
 
 ⚠️ 对比强制解包：
 - 强制解包 (!)：如果 nil 会崩溃
 - 可选链 (?)：如果 nil 返回 nil，安全
 
 📋 最佳实践：
 - 优先使用可选链而不是强制解包
 - 结合可选绑定处理结果
 - 用于防御性编程
 */
let emptyPerson = Person2()

// 以下代码不会崩溃，只是返回 nil
let _ = emptyPerson.residence?.address?.street  // 多层可选链
let _ = emptyPerson.residence?.numberOfRooms     // 访问属性
let _ = emptyPerson.residence?[0]                // 访问下标

print("可选链示例完成")

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ 可选链使用 ? 安全访问可选值的成员                           │
 │ ✅ 如果任何一环为 nil，整个表达式返回 nil                      │
 │ ✅ 返回值总是可选类型                                         │
 │ ✅ 可以多层链接：a?.b?.c?.d                                   │
 │ ✅ 可用于属性、方法、下标                                     │
 │ ✅ 比强制解包 (!) 更安全                                      │
 │                                                             │
 │ 🔍 可选链 vs 强制解包：                                       │
 │   - 可选链 (?): 安全，nil 返回 nil                           │
 │   - 强制解包 (!): 危险，nil 会崩溃                            │
 │                                                             │
 │ 📝 使用建议：                                                │
 │   - 不确定值是否为 nil 时，使用可选链                         │
 │   - 确定值不为 nil 时，才使用强制解包                         │
 │   - 结合 if let 或 guard let 处理结果                        │
 └─────────────────────────────────────────────────────────────┘
 */
