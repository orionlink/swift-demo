// MARK: - 自动引用计数 (ARC)
// ARC 自动管理类的内存分配和释放

// ====================
// ARC 工作原理 - Swift 1.0
// ====================
/*
 ARC 的工作原理：
 1. 创建类实例时，ARC 分配内存
 2. 实例不再需要时，ARC 释放内存
 3. 通过引用计数跟踪实例的使用情况
 4. 引用计数为 0 时，实例被释放
 */

class Person {
    let name: String

    init(name: String) {
        self.name = name
        print("\(name) 正在被初始化")
    }

    deinit {
        print("\(name) 正在被释放")
    }
}

// 引用计数示例
var reference1: Person?
var reference2: Person?
var reference3: Person?

// 创建实例，引用计数 = 1
reference1 = Person(name: "张三")  // 张三 正在被初始化

// 增加引用，引用计数 = 2
reference2 = reference1

// 增加引用，引用计数 = 3
reference3 = reference1

// 减少引用，引用计数 = 2
reference1 = nil

// 减少引用，引用计数 = 1
reference2 = nil

// 减少引用，引用计数 = 0，实例被释放
reference3 = nil  // 张三 正在被释放

// ====================
// 循环强引用 - Swift 1.0
// ====================
// 两个实例互相强引用，导致都无法被释放

class Apartment {
    let unit: String
    var tenant: Person2?  // 可选强引用

    init(unit: String) {
        self.unit = unit
    }

    deinit {
        print("公寓 \(unit) 正在被释放")
    }
}

class Person2 {
    let name: String
    var apartment: Apartment?  // 可选强引用

    init(name: String) {
        self.name = name
    }

    deinit {
        print("人物 \(name) 正在被释放")
    }
}

var john: Person2?
var unit4A: Apartment?

john = Person2(name: "John")
unit4A = Apartment(unit: "4A")

// 创建循环引用！
john?.apartment = unit4A
unit4A?.tenant = john

// 断开外部引用，但实例不会被释放（循环引用）
john = nil
unit4A = nil
// 注意：没有打印释放信息，内存泄漏！

// ====================
// 弱引用解决循环引用 - Swift 1.0
// ====================
// weak 引用不会增加引用计数

class Person3 {
    let name: String
    var apartment: Apartment2?

    init(name: String) {
        self.name = name
    }

    deinit {
        print("人物 \(name) 正在被释放")
    }
}

class Apartment2 {
    let unit: String
    weak var tenant: Person3?  // 弱引用

    init(unit: String) {
        self.unit = unit
    }

    deinit {
        print("公寓 \(unit) 正在被释放")
    }
}

var mike: Person3?
var unit4B: Apartment2?

mike = Person3(name: "Mike")
unit4B = Apartment2(unit: "4B")

mike?.apartment = unit4B
unit4B?.tenant = mike

// 正确释放
mike = nil  // 人物 Mike 正在被释放
unit4B = nil  // 公寓 4B 正在被释放

// ====================
// 无主引用 - Swift 1.0
// ====================
// unowned 引用假设实例始终有值
// 适用于实例生命周期相同或更长的情况

class Customer {
    let name: String
    var card: CreditCard?

    init(name: String) {
        self.name = name
    }

    deinit {
        print("客户 \(name) 正在被释放")
    }
}

class CreditCard {
    let number: UInt64
    unowned let customer: Customer  // 无主引用

    init(number: UInt64, customer: Customer) {
        self.number = number
        self.customer = customer
    }

    deinit {
        print("信用卡 #\(number) 正在被释放")
    }
}

var customer: Customer? = Customer(name: "李四")
customer?.card = CreditCard(number: 1234_5678_9012_3456, customer: customer!)

customer = nil  // 客户 李四 正在被释放，信用卡 #... 正在被释放

// ====================
// 无主引用和隐式解包可选值 - Swift 1.0
// ====================

class Country {
    let name: String
    var capitalCity: City!  // 隐式解包可选值

    init(name: String, capitalName: String) {
        self.name = name
        self.capitalCity = City(name: capitalName, country: self)
    }

    deinit {
        print("国家 \(name) 正在被释放")
    }
}

class City {
    let name: String
    unowned let country: Country

    init(name: String, country: Country) {
        self.name = name
        self.country = country
    }

    deinit {
        print("城市 \(name) 正在被释放")
    }
}

var country: Country? = Country(name: "中国", capitalName: "北京")
print("首都: \(country!.capitalCity.name)")
country = nil  // 两个实例都被释放

// ====================
// 闭包引起的循环引用 - Swift 1.0
// ====================

class HTMLElement {
    let name: String
    let text: String?

    // 使用 lazy 延迟初始化闭包
    lazy var asHTML: () -> String = {
        [unowned self] in  // 捕获 self 为无主引用
        if let text = self.text {
            return "<\(self.name)>\(text)</\(self.name)>"
        } else {
            return "<\(self.name) />"
        }
    }

    init(name: String, text: String? = nil) {
        self.name = name
        self.text = text
    }

    deinit {
        print("HTMLElement \(name) 正在被释放")
    }
}

var heading: HTMLElement? = HTMLElement(name: "h1", text: "标题")
print(heading?.asHTML() ?? "")
heading = nil  // 正确释放

// ====================
// weak vs unowned 选择 - Swift 1.0
// ====================
/*
 weak (弱引用)：
 - 引用可能变为 nil
 - 类型是可选的
 - 访问时需要解包

 unowned (无主引用)：
 - 引用始终有值
 - 类型不是可选的
 - 如果引用被释放后访问会崩溃
 */

print("\nARC 示例完成")
