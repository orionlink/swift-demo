// MARK: - 继承
// 继承是类区分于其他类型的基本特征

// ====================
// 继承基础 - Swift 1.0
// ====================
// 一个类可以继承另一个类的属性、方法和其他特征

/// 基类 - 没有继承任何其他类的类
class Vehicle {
    /// 当前速度
    var currentSpeed = 0.0

    /// 描述信息
    var description: String {
        return "以 \(currentSpeed) 公里/小时的速度行驶"
    }

    /// 发出声音
    func makeNoise() {
        // 基类方法 - 可以被子类重写
        print("发出某种声音")
    }
}

// 创建基类实例
let someVehicle = Vehicle()
print("车辆: \(someVehicle.description)")

// ====================
// 子类化 - Swift 1.0
// ====================
// 子类在冒号后面指定超类

/// 自行车 - 继承自 Vehicle
class Bicycle: Vehicle {
    /// 是否有篮子
    var hasBasket = false
}

let bicycle = Bicycle()
bicycle.hasBasket = true
bicycle.currentSpeed = 15.0
print("自行车: \(bicycle.description)")

/// 双人自行车 - 继承自 Bicycle
class Tandem: Bicycle {
    /// 当前乘客数
    var currentNumberOfPassengers = 0
}

let tandem = Tandem()
tandem.hasBasket = true
tandem.currentNumberOfPassengers = 2
tandem.currentSpeed = 22.0
print("双人自行车: \(tandem.description)")

// ====================
// 重写方法 - Swift 1.0
// ====================
// 使用 override 关键字重写超类的实例方法或类型方法

/// 火车 - 继承自 Vehicle
class Train: Vehicle {
    /// 重写 makeNoise 方法
    override func makeNoise() {
        print("呜呜！")
    }
}

let train = Train()
train.makeNoise()  // 呜呜！

// ====================
// 重写属性 - Swift 1.0
// ====================
// 可以重写继承的实例属性或类型属性

/// 汽车 - 重写属性
class Car: Vehicle {
    /// 档位
    var gear = 1

    /// 重写计算属性
    override var description: String {
        return super.description + "，档位 \(gear)"
    }
}

let car = Car()
car.currentSpeed = 25.0
car.gear = 3
print("汽车: \(car.description)")

// ====================
// 重写属性观察器 - Swift 1.0
// ====================
// 可以为继承的属性添加观察器

/// 自动挡汽车 - 重写属性观察器
class AutomaticCar: Car {
    /// 重写 currentSpeed 属性，添加观察器
    override var currentSpeed: Double {
        didSet {
            // 根据速度自动换挡
            gear = Int(currentSpeed / 10.0) + 1
        }
    }
}

let automatic = AutomaticCar()
automatic.currentSpeed = 35.0
print("自动挡汽车: \(automatic.description)")

// ====================
// 防止重写 - Swift 1.0
// ====================
// 使用 final 关键字防止方法、属性或下标被重写

class FinalExample {
    /// 不能被子类重写的方法
    final func cannotBeOverridden() {
        print("这个方法不能被重写")
    }

    /// 不能被子类重写的属性
    final var readOnlyProperty: String {
        return "只读属性"
    }
}

/// final class 不能被继承
final class CannotBeSubclassed {
    // 整个类都不能被继承
}

// ❌ 编译错误：CannotBeSubclassed 不能被继承
// class SubclassOfFinal: CannotBeSubclassed { }

// ====================
// 继承的实际应用 - Swift 1.0
// ====================

/// 形状基类
class Shape {
    /// 名称
    var name: String

    init(name: String) {
        self.name = name
    }

    /// 计算面积（子类重写）
    func area() -> Double {
        return 0.0
    }

    /// 计算周长（子类重写）
    func perimeter() -> Double {
        return 0.0
    }

    /// 描述
    func describe() -> String {
        return "\(name): 面积 = \(area()), 周长 = \(perimeter())"
    }
}

/// 圆形
class Circle: Shape {
    var radius: Double

    init(radius: Double) {
        self.radius = radius
        super.init(name: "圆形")
    }

    override func area() -> Double {
        return Double.pi * radius * radius
    }

    override func perimeter() -> Double {
        return 2 * Double.pi * radius
    }
}

/// 矩形
class Rectangle: Shape {
    var width: Double
    var height: Double

    init(width: Double, height: Double) {
        self.width = width
        self.height = height
        super.init(name: "矩形")
    }

    override func area() -> Double {
        return width * height
    }

    override func perimeter() -> Double {
        return 2 * (width + height)
    }
}

/// 正方形（继承自矩形）
class Square: Rectangle {
    init(side: Double) {
        super.init(width: side, height: side)
        self.name = "正方形"
    }
}

let circle = Circle(radius: 5)
print(circle.describe())

let rectangle = Rectangle(width: 10, height: 20)
print(rectangle.describe())

let square = Square(side: 10)
print(square.describe())

// ====================
// 多态 - Swift 1.0
// ====================
// 子类实例可以作为超类类型使用

let shapes: [Shape] = [
    Circle(radius: 3),
    Rectangle(width: 4, height: 5),
    Square(side: 6)
]

for shape in shapes {
    print(shape.describe())
}

// ====================
// 使用 super 访问超类 - Swift 1.0
// ====================
class Animal {
    var name: String

    init(name: String) {
        self.name = name
    }

    func speak() -> String {
        return "\(name) 发出声音"
    }
}

class Dog: Animal {
    var breed: String

    init(name: String, breed: String) {
        self.breed = breed
        super.init(name: name)
    }

    override func speak() -> String {
        // 调用超类方法
        return super.speak() + "，汪汪！"
    }

    func fetch() {
        print("\(name) 去捡球")
    }
}

let dog = Dog(name: "旺财", breed: "金毛")
print(dog.speak())  // 旺财 发出声音，汪汪！
dog.fetch()
