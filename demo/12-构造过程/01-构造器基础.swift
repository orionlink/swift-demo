// MARK: - 构造过程
/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📚 知识点：Swift 构造过程 (Initialization)                   │
 ├─────────────────────────────────────────────────────────────┤
 │ 1. 构造过程是准备类、结构体或枚举实例的过程                    │
 │ 2. 使用 init 关键字定义构造器                                 │
 │ 3. 所有存储属性必须在构造完成前有初始值                       │
 │                                                             │
 │ ⭐️ 核心概念：                                                │
 │ - 指定构造器（Designated Initializer）：主要构造器           │
 │ - 便利构造器（Convenience Initializer）：辅助构造器          │
 │ - 可失败构造器（Failable Initializer）：可能返回 nil         │
 │ - 必要构造器（Required Initializer）：子类必须实现           │
 │                                                             │
 │ ⚠️ 两段式构造：                                              │
 │ - 第一阶段：初始化所有存储属性                               │
 │ - 第二阶段：可以修改属性和访问 self                          │
 └─────────────────────────────────────────────────────────────┘
 */

// ====================
// 构造器基础 - Swift 1.0
// ====================
/*
 💡 核心概念：使用 init 关键字定义构造器
 - 每个类/结构体至少有一个构造器
 - 构造器的作用是初始化所有存储属性
 - 可以定义多个构造器（重载）
 
 ⚠️ 注意：
 - 构造器没有返回值（隐式返回新实例）
 - 构造器可以抛出错误（init throws）
 - 构造器参数可以同时有外部名和内部名
 */

/// 简单结构体的构造器
struct Fahrenheit {
    var temperature: Double

    /// 无参数构造器（默认构造器）
    init() {
        temperature = 32.0
    }

    /// 带参数构造器（带参数标签）
    init(fromCelsius celsius: Double) {
        temperature = celsius * 9 / 5 + 32
    }

    /// 使用华氏度初始化（无参数标签，使用 _）
    init(_ fahrenheit: Double) {
        temperature = fahrenheit
    }
}

let f1 = Fahrenheit()
print("默认温度: \(f1.temperature)°F")  // 32.0°F

let f2 = Fahrenheit(fromCelsius: 0)
print("摄氏 0° = \(f2.temperature)°F")  // 32.0°F

let f3 = Fahrenheit(100)
print("华氏 100° = \(f3.temperature)°F")  // 100.0°F

// ====================
// 默认构造器 - Swift 1.0
// ====================
/*
 💡 核心概念：自动生成的构造器
 - 结构体/类：没有自定义构造器时，自动获得无参构造器
 - 结构体：自动获得成员构造器（Memberwise Initializer）
 
 ⚠️ 注意：
 - 一旦定义了任何自定义构造器，默认构造器就不再自动生成
 - 如果需要保留默认构造器，可以在 extension 中添加自定义构造器
 */
struct Celsius {
    var temperature: Double = 0.0  // 有默认值
}

let c = Celsius(temperature: 25.0)  // 自动生成的成员构造器

// ====================
// 结构体的成员构造器 - Swift 1.0
// ====================
/*
 💡 核心概念：结构体自动生成成员构造器
 - 包含所有属性的参数
 - 可以省略有默认值的参数
 
 ⚠️ 注意：
 - 类没有自动生成的成员构造器
 - 自定义构造器会覆盖默认的成员构造器
 */
struct Size {
    var width = 0.0
    var height = 0.0
}

let size = Size(width: 10, height: 20)
print("尺寸: \(size.width) x \(size.height)")

// ====================
// 类的构造器 - Swift 1.0
// ====================
class Person {
    var name: String
    var age: Int

    /// 指定构造器
    init(name: String, age: Int) {
        self.name = name
        self.age = age
    }

    /// 便利构造器 - 使用 convenience 修饰
    /// 指定构造器不允许“横向调用”。它必须自己老老实实地初始化所有属性，或者调用父类的初始化方法。
    /// 只有标记为 convenience 的构造器，才有权限通过 self.init 去“抄近道”。
    convenience init(name: String) {
        self.init(name: name, age: 0)
    }

    func introduce() -> String {
        return "我是 \(name)，\(age) 岁"
    }
}

let p1 = Person(name: "张三", age: 25)
let p2 = Person(name: "李四")  // 使用便利构造器
print(p1.introduce())
print(p2.introduce())

// ====================
// 指定构造器和便利构造器 - Swift 1.0
// ====================
/*
 指定构造器：
 - 主要构造器，初始化所有属性
 - 调用超类的指定构造器

 便利构造器：
 - 使用 convenience 修饰
 - 必须调用同一类的其他构造器
 - 用于提供快捷初始化方式
 */

class Food {
    var name: String

    /// 指定构造器
    init(name: String) {
        self.name = name
    }

    /// 便利构造器
    convenience init() {
        self.init(name: "[未命名]")
    }
}

class RecipeIngredient: Food {
    var quantity: Int

    /// 指定构造器
    init(name: String, quantity: Int) {
        self.quantity = quantity
        super.init(name: name)
    }

    /// 重写超类的指定构造器为便利构造器
    override convenience init(name: String) {
        self.init(name: name, quantity: 1)
    }
}

let ingredient1 = RecipeIngredient()
let ingredient2 = RecipeIngredient(name: "鸡蛋")
let ingredient3 = RecipeIngredient(name: "面粉", quantity: 500)

print("\(ingredient1.name): \(ingredient1.quantity)")
print("\(ingredient2.name): \(ingredient2.quantity)")
print("\(ingredient3.name): \(ingredient3.quantity)")

// ====================
// 两段式构造过程 - Swift 1.0
// ====================
/*
 💡 核心概念：Swift 使用两段式构造过程
 - 确保所有属性在使用前都被正确初始化
 - 防止属性被意外修改
 
 📋 第一阶段：自下而上初始化（从子类到父类）
 1. 子类的指定构造器初始化子类引入的所有属性
 2. 子类构造器调用超类的指定构造器
 3. 超类构造器初始化超类的属性
 4. 重复直到到达继承链顶部（基类）
 
 📋 第二阶段：自上而下定制（从父类到子类）
 1. 可以修改属性（包括超类属性）
 2. 可以访问 self
 3. 可以调用实例方法
 
 ⚠️ 安全检查：
 - 编译器会验证构造过程的安全性
 - 确保所有属性都被初始化
 */

// ====================
// 构造器的继承 - Swift 1.0
// ====================
/*
 💡 核心概念：构造器的继承规则
 
 📋 规则 1：子类不会默认继承超类的构造器
 - 与方法不同，构造器默认不继承
 - 防止子类意外继承不合适的构造器
 
 📋 规则 2：自动继承条件
 - 如果子类定义了所有超类的指定构造器（或继承）
 - 则自动继承超类的便利构造器
 
 📋 规则 3：无指定构造器
 - 如果子类没有定义任何指定构造器
 - 则自动继承超类的所有构造器
 */

// ====================
// 可失败构造器 - Swift 1.0
// ====================
/*
 💡 核心概念：init? 定义可失败构造器
 - 返回可选值类型
 - 失败时返回 nil
 - 常用于验证参数
 
 ⚠️ 注意：
 - init? 和 init 可以共存（重载）
 - init! 返回隐式解包可选值（不推荐）
 - 枚举和结构体也可以有可失败构造器
 */
struct Animal {
    let species: String

    /// 可失败构造器：验证参数
    init?(species: String) {
        if species.isEmpty {
            return nil  // 返回 nil 表示失败
        }
        self.species = species
    }
}

let a1 = Animal(species: "猫")  // Animal?
let a2 = Animal(species: "")    // nil

if let animal = a1 {
    print("动物种类: \(animal.species)")
}

// ====================
// 必要构造器 - Swift 1.0
// ====================
/*
 💡 核心概念：required 修饰符
 - 要求所有子类必须实现该构造器
 - 子类实现时也必须加 required
 - 不需要 override（因为是 required）
 
 ⚠️ 使用场景：
 - 协议要求
 - 工厂模式
 - 确保子类有特定初始化方式
 */
class Game {
    var name: String

    /// 必要构造器：子类必须实现
    required init(name: String) {
        self.name = name
    }
}

class BoardGame: Game {
    var players: Int

    /// 子类必须实现 required 构造器
    required init(name: String) {
        self.players = 2
        super.init(name: name)
    }

    /// 附加构造器
    init(name: String, players: Int) {
        self.players = players
        super.init(name: name)
    }
}

// ====================
// 枚举的构造器 - Swift 1.0
// ====================
/*
 💡 核心概念：枚举也可以有构造器
 - 用于根据参数选择 case
 - 常用于从原始值或符号初始化
 
 ⚠️ 注意：
 - 枚举的构造器必须设置 self 为某个 case
 - 可失败构造器常用于验证输入
 */
enum TemperatureUnit {
    case kelvin, celsius, fahrenheit

    /// 可失败构造器：从符号初始化
    init?(symbol: Character) {
        switch symbol {
        case "K": self = .kelvin
        case "C": self = .celsius
        case "F": self = .fahrenheit
        default: return nil  // 无效符号返回 nil
        }
    }
}

let unit = TemperatureUnit(symbol: "C")
print("温度单位: \(unit ?? .celsius)")

/*
 ┌─────────────────────────────────────────────────────────────┐
 │ 📝 本节总结                                                  │
 ├─────────────────────────────────────────────────────────────┤
 │ ✅ init 定义构造器，初始化所有存储属性                        │
 │ ✅ 指定构造器：主要构造器，初始化所有属性                      │
 │ ✅ 便利构造器：convenience 修饰，调用其他构造器                │
 │ ✅ 两段式构造：先初始化属性，再定制                           │
 │ ✅ init? 可失败构造器，可能返回 nil                           │
 │ ✅ required 必要构造器，子类必须实现                          │
 │                                                             │
 │ 🔍 结构体 vs 类的构造器：                                    │
 │   - 结构体：自动生成成员构造器                               │
 │   - 类：没有自动生成的成员构造器                             │
 │   - 结构体：没有指定/便利构造器的概念                         │
 │   - 类：有严格的构造器代理规则                               │
 └─────────────────────────────────────────────────────────────┘
 */
