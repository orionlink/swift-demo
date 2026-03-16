// MARK: - 属性观察器
// 属性观察器监控和响应属性值的变化

// ====================
// 属性观察器基础 - Swift 1.0
// ====================
/*
 属性观察器有两种：
 - willSet: 在值被存储之前调用（新值作为参数）
 - didSet: 在值被存储之后调用（旧值作为参数）
 */

/// 步数计数器 - 演示属性观察器
struct StepCounter {
    /// 总步数
    var totalSteps: Int = 0 {
        /// willSet: 值即将被设置
        /// newTotalSteps 是即将设置的新值（默认参数名是 newValue）
        willSet(newTotalSteps) {
            print("即将将步数从 \(totalSteps) 设置为 \(newTotalSteps)")
        }
        /// didSet: 值已经被设置
        /// oldValue 是设置之前的旧值（默认参数名是 oldValue）
        didSet {
            if totalSteps > oldValue {
                print("增加了 \(totalSteps - oldValue) 步")
            }
            print("步数已从 \(oldValue) 变为 \(totalSteps)")
        }
    }
}

// 使用示例
var stepCounter = StepCounter()
stepCounter.totalSteps = 200
/*
 输出:
 即将将步数从 0 设置为 200
 增加了 200 步
 步数已从 0 变为 200
 */

stepCounter.totalSteps = 360
/*
 输出:
 即即将将步数从 200 设置为 360
 增加了 160 步
 步数已从 200 变为 360
 */

// ====================
// 简化的参数名 - Swift 1.0
// ====================
// willSet 默认参数名: newValue
// didSet 默认参数名: oldValue

struct SimplifiedObserver {
    var value: Int = 0 {
        willSet {
            // 使用默认参数名 newValue
            print("值将从 \(value) 变为 \(newValue)")
        }
        didSet {
            // 使用默认参数名 oldValue
            print("值已从 \(oldValue) 变为 \(value)")
        }
    }
}

// ====================
// willSet 和 didSet 的执行时机 - Swift 1.0
// ====================
/*
 执行顺序：
 1. willSet 被调用（此时属性仍是旧值）
 2. 属性值被设置
 3. didSet 被调用（此时属性已是新值）

 注意：
 - 在 willSet 中，self.value 是旧值，newValue 是新值
 - 在 didSet 中，self.value 是新值，oldValue 是旧值
 - 在 didSet 中可以再次修改属性值
 */

struct DetailedObserver {
    var number: Int = 0 {
        willSet {
            print("[willSet] 当前值: \(number), 新值: \(newValue)")
        }
        didSet {
            print("[didSet] 旧值: \(oldValue), 当前值: \(number)")
            // 可以在 didSet 中再次修改值
            if number < 0 {
                print("值不能为负，重置为 0")
                number = 0 // 不会触发 willSet/didSet 循环调用，因为 Swift 会检测到这种情况并避免无限循环
            }
        }
    }
}

var observer = DetailedObserver()
observer.number = 10
observer.number = -5  // 会被重置为 0

// ====================
// 类中的属性观察器 - Swift 1.0
// ====================
class ProgressTracker {
    /// 进度（0-100）
    var progress: Double = 0 {
        willSet {
            let percentage = Int(newValue)
            print("进度即将更新为 \(percentage)%")
        }
        didSet {
            // 确保进度在有效范围内
            if progress > 100 {
                progress = 100
                print("进度已达到 100%")
            } else if progress < 0 {
                progress = 0
                print("进度不能为负数")
            }

            // 检查是否完成
            if progress == 100 && oldValue != 100 {
                print("🎉 任务完成！")
            }
        }
    }

    /// 完成状态
    var isCompleted: Bool {
        return progress >= 100
    }

    /// 更新进度
    func update(by amount: Double) {
        progress += amount
    }
}

let tracker = ProgressTracker()
tracker.progress = 25
tracker.update(by: 30)
tracker.update(by: 50)

// ====================
// 继承属性的观察器 - Swift 1.0
// ====================
// 子类可以为继承的属性添加观察器

class BaseClass {
    var value: Int = 0 {
        willSet { print("BaseClass willSet: \(newValue)") }
        didSet { print("BaseClass didSet: \(oldValue) -> \(value)") }
    }
}

class DerivedClass: BaseClass {
    // 为继承的属性添加观察器
    override var value: Int {
        willSet { print("DerivedClass willSet: \(newValue)") }
        didSet { print("DerivedClass didSet: \(oldValue) -> \(value)") }
    }
}

/*
 当设置 DerivedClass 的 value 时，观察器执行顺序：
 1. DerivedClass.willSet
 2. BaseClass.willSet
 3. 值被设置
 4. BaseClass.didSet
 5. DerivedClass.didSet
 */

let derived = DerivedClass()
derived.value = 10

// ====================
// 计算属性的观察器 - Swift 1.0
// ====================
// 计算属性通过 getter 和 setter 监控变化
// 不能为计算属性添加 willSet/didSet

class TemperatureMonitor {
    /// 摄氏温度（存储属性）
    private var _celsius: Double = 0

    /// 摄氏温度（计算属性，可以在这里处理变化）
    var celsius: Double {
        get { return _celsius }
        set {
            let oldValue = _celsius
            _celsius = newValue
            // 在 setter 中处理变化
            if _celsius > oldValue {
                print("温度上升了 \(_celsius - oldValue)°")
            }
        }
    }

    /// 华氏温度（只读计算属性）
    var fahrenheit: Double {
        return _celsius * 9 / 5 + 32
    }
}

// ====================
// 属性观察器的实际应用 - Swift 1.0
// ====================

/// 用户模型 - 使用属性观察器触发 UI 更新
class User {
    /// 用户名
    var name: String = "" {
        didSet {
            // 当用户名改变时，触发通知
            notifyNameChanged()
        }
    }

    /// 年龄
    var age: Int = 0 {
        willSet {
            print("年龄将从 \(age) 变为 \(newValue)")
        }
        didSet {
            // 验证年龄有效性
            if age < 0 {
                age = 0
            } else if age > 150 {
                age = 150
            }
        }
    }

    /// 邮箱
    var email: String = "" {
        didSet {
            // 验证邮箱格式
            if !email.contains("@") {
                print("警告：邮箱格式可能不正确")
            }
        }
    }

    /// 通知用户名已改变
    private func notifyNameChanged() {
        print("用户名已更新为: \(name)")
    }
}

let user = User()
user.name = "张三"
user.age = 25
user.email = "test@example.com"

// ====================
// 属性包装器与观察器 - Swift 5.1
// ====================
// 属性包装器可以封装观察逻辑

// 最基础的属性包装器示例
@propertyWrapper
struct SimpleWrapper {
    // 1. 必须有这个名字的属性
    /*
    var wrappedValue = 10 // 可以这样
    var wrappedValue: Int      // 也可以这样，但是都失去了失去了“包装”的意义
    */
    var wrappedValue: Int { // 必须有类型注解
        get { return 10 }
        set { print("设置了新值 \(newValue)，但被忽略了") }
    }
}

@propertyWrapper
struct Clamped<T: Comparable> {
    var value: T
    let range: ClosedRange<T>

    var wrappedValue: T {
        get { value }
        set {
            let oldValue = value
            value = min(max(newValue, range.lowerBound), range.upperBound)
            if value != oldValue {
                print("值已从 \(oldValue) 变为 \(value)")
            }
        }
    }

    init(wrappedValue: T, _ range: ClosedRange<T>) {
        self.range = range
        self.value = min(max(wrappedValue, range.lowerBound), range.upperBound)
    }
}

struct GameSettings {
    /// 音量（0-100）
    @Clamped(0...100) var volume: Int = 50

    /// 亮度（0-100）
    @Clamped(0...100) var brightness: Int = 50
}

var settings = GameSettings()
settings.volume = 150  // 会被限制为 100
settings.brightness = -10  // 会被限制为 0

// “三位一体”规则
// @propertyWrapper：标记这个结构体是包装器。
// var wrappedValue：定义对外暴露的计算逻辑。
// init(wrappedValue:)：定义如何接收等号右边的初始值。
// wrappedValue 在这里不是一个普通的变量名，它是一个协议级的关键字。
@propertyWrapper
struct SmallNumber {
    private var maximum: Int
    private var number: Int


    var wrappedValue: Int {
        get { return number }
        set { number = min(newValue, maximum) }
    }

    init() {
        maximum = 12
        number = 0
    }
    init(wrappedValue: Int) {
        maximum = 12
        number = min(wrappedValue, maximum)
    }
    init(wrappedValue: Int, maximum: Int) {
        self.maximum = maximum
        number = min(wrappedValue, maximum)
    }
}

struct UnitRectangle {
    @SmallNumber var height: Int = 1
    @SmallNumber var width: Int = 1
}
var unitRectangle = UnitRectangle()
print(unitRectangle.height, unitRectangle.width)

struct NarrowRectangle {
    @SmallNumber(wrappedValue: 2, maximum: 5) var height: Int
    @SmallNumber(wrappedValue: 3, maximum: 4) var width: Int
}
var narrowRectangle = NarrowRectangle()
print(narrowRectangle.height, narrowRectangle.width)
// 打印 "2 3"。
narrowRectangle.height = 100
narrowRectangle.width = 100
print(narrowRectangle.height, narrowRectangle.width)
// 打印 "5 4"。


struct MixedRectangle {
    @SmallNumber var height: Int = 1
    @SmallNumber(maximum: 9) var width: Int = 2
}
// 把 MixedRectangle “翻译”成编译器眼里的样子
struct MixedRectangle2 {
    private var _height: SmallNumber = SmallNumber(wrappedValue: 1)
    private var _width: SmallNumber = SmallNumber(wrappedValue: 2, maximum: 9)

    var height: Int {
        get { return _height.wrappedValue }
        set { _height.wrappedValue = newValue }
    }

    var width: Int {
        get { return _width.wrappedValue }
        set { _width.wrappedValue = newValue }
    }
}
var mixedRectangle = MixedRectangle()
print(mixedRectangle.height)
// 打印 "1"。
mixedRectangle.height = 20
print(mixedRectangle.height)
// 打印 "12"。

/*
从属性包装器中呈现一个值
除了被包装的值之外，属性包装器还可以通过定义被呈现值来提供额外的功能——例如，
管理数据库访问的属性包装器可以在其被呈现值上暴露一个 flushDatabaseConnection() 方法。
被呈现值的名称与被包装值相同，只是以美元符号 ($) 开头。由于代码中不能定义以 $ 开头的属性，
因此被呈现值不会与定义的属性产生冲突。
*/
@propertyWrapper
struct SmallNumber3 {
    private var number: Int
    // 必须是 projectedValue, 但是类型自定义
    private(set) var projectedValue: String


    var wrappedValue: Int {
        get { return number }
        set {
            if newValue > 12 {
                number = 12
                projectedValue = "true"
            } else {
                number = newValue
                projectedValue = "false"
            }
        }
    }


    init() {
        self.number = 0
        self.projectedValue = "true"
    }
}
struct SomeStructure {
    @SmallNumber3 var someNumber: Int
}
var someStructure = SomeStructure()
someStructure.someNumber = 4
print(someStructure.$someNumber)
// 打印 "false"。
someStructure.someNumber = 55
print(someStructure.$someNumber)
// 打印 "true"。

// ====================
// 全局和局部变量观察器 - Swift 1.0
// ====================
// 全局变量和局部变量也可以有观察器

func localVariableObserver() {
    var localValue: Int = 0 {
        willSet { print("局部变量即将变为 \(newValue)") }
        didSet { print("局部变量已从 \(oldValue) 变为 \(localValue)") }
    }

    localValue = 10
    localValue = 20
}

localVariableObserver()

// 全局变量
var globalCounter: Int = 0 {
    willSet { print("全局计数器即将变为 \(newValue)") }
    didSet { print("全局计数器已从 \(oldValue) 变为 \(globalCounter)") }
}

globalCounter = 5
