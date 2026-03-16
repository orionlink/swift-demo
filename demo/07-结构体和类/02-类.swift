// MARK: - 类 (Class)
// Swift 类是引用类型

// ====================
// 类定义 - Swift 1.0
// ====================
class Person {
    var name: String
    var age: Int

    init(name: String, age: Int) {
        self.name = name
        self.age = age
    }

    func introduce() -> String {
        return "I'm \(name), \(age) years old."
    }
}

let person = Person(name: "Alice", age: 30)
print(person.introduce())

// ====================
// 类是引用类型 - Swift 1.0
// ====================
let person2 = person  // 引用拷贝，指向同一个对象
person2.name = "Bob"
print(person.name)   // "Bob"（原对象也被修改）
print(person2.name)  // "Bob"

// 与结构体对比
struct PersonStruct {
    var name: String
}
var struct1 = PersonStruct(name: "Charlie")
var struct2 = struct1  // 值拷贝
struct2.name = "David"
print(struct1.name)  // "Charlie"（未被修改）
print(struct2.name)  // "David"

// ====================
// 恒等运算符 - Swift 1.0
// ====================
// === 和 !== 判断两个引用是否指向同一对象
if person === person2 {
    print("Same instance")
}

if person !== Person(name: "Bob", age: 30) {
    print("Different instances")
}

// ====================
// 继承 - Swift 1.0
// ====================
class Vehicle {
    var currentSpeed = 0.0

    var description: String {
        return "traveling at \(currentSpeed) miles per hour"
    }

    func makeNoise() {
        // 基类方法
    }
}

class Bicycle: Vehicle {
    var hasBasket = false
}

let bicycle = Bicycle()
bicycle.currentSpeed = 15.0
print("Bicycle: \(bicycle.description)")

// 子类可以继续被继承
class Tandem: Bicycle {
    var currentNumberOfPassengers = 0
}

// ====================
// 重写 - Swift 1.0
// ====================
class Train: Vehicle {
    override func makeNoise() {
        print("Choo Choo")
    }
}

let train = Train()
train.makeNoise()

// 重写属性
class Car: Vehicle {
    var gear = 1
    override var description: String {
        return super.description + " in gear \(gear)"
    }
}

let car = Car()
car.currentSpeed = 25.0
car.gear = 3
print("Car: \(car.description)")

// 重写属性观察器
class AutomaticCar: Car {
    override var currentSpeed: Double {
        didSet {
            gear = Int(currentSpeed / 10.0) + 1
        }
    }
}

let automatic = AutomaticCar()
automatic.currentSpeed = 35.0
print("AutomaticCar: \(automatic.description)")

// ====================
// final 防止重写 - Swift 1.0
// ====================
class FinalClass {
    final func cannotBeOverridden() {
        // 不能被子类重写
    }
}

// final class 不能被继承
final class CannotBeSubclassed {
    // 整个类不能被继承
}

// ====================
// 构造器 - Swift 1.0
// ====================
class Food {
    var name: String

    init(name: String) {
        self.name = name
    }

    convenience init() {
        self.init(name: "[Unnamed]")
    }
}

let namedMeat = Food(name: "Bacon")
let mysteryMeat = Food()

class RecipeIngredient: Food {
    var quantity: Int

    init(name: String, quantity: Int) {
        self.quantity = quantity
        super.init(name: name)
    }

    override convenience init(name: String) {
        self.init(name: name, quantity: 1)
    }
}

let oneMysteryItem = RecipeIngredient()
let oneBacon = RecipeIngredient(name: "Bacon")
let sixEggs = RecipeIngredient(name: "Eggs", quantity: 6)

// ====================
// 析构器 - Swift 1.0
// ====================
class Bank {
    static var coinsInBank = 10_000
    static func distribute(coins numberOfCoinsRequested: Int) -> Int {
        let numberOfCoinsToVend = min(numberOfCoinsRequested, coinsInBank)
        coinsInBank -= numberOfCoinsToVend
        return numberOfCoinsToVend
    }
    static func receive(coins: Int) {
        coinsInBank += coins
    }
}

class Player {
    var coinsInPurse: Int
    init(coins: Int) {
        coinsInPurse = Bank.distribute(coins: coins)
    }
    deinit {
        Bank.receive(coins: coinsInPurse)
        print("Player deinitialized")
    }
}

var playerOne: Player? = Player(coins: 100)
print("Player has \(playerOne!.coinsInPurse) coins")
print("Bank has \(Bank.coinsInBank) coins")
playerOne = nil  // 析构器被调用

// ====================
// 可选链 - Swift 1.0
// ====================
class Residence {
    var numberOfRooms = 1
}

class Person2 {
    var residence: Residence?
}

let john = Person2()
let roomCount = john.residence?.numberOfRooms  // nil（可选链）
if let roomCount = john.residence?.numberOfRooms {
    print("John's residence has \(roomCount) room(s).")
} else {
    print("Unable to retrieve the number of rooms.")
}

john.residence = Residence()
if let roomCount = john.residence?.numberOfRooms {
    print("John's residence has \(roomCount) room(s).")  // 1
}

// ====================
// 类型转换 - Swift 1.0
// ====================
class MediaItem {
    var name: String
    init(name: String) {
        self.name = name
    }
}

class Movie: MediaItem {
    var director: String
    init(name: String, director: String) {
        self.director = director
        super.init(name: name)
    }
}

class Song: MediaItem {
    var artist: String
    init(name: String, artist: String) {
        self.artist = artist
        super.init(name: name)
    }
}

let library: [MediaItem] = [
    Movie(name: "Casablanca", director: "Michael Curtiz"),
    Song(name: "Blue Suede Shoes", artist: "Elvis Presley"),
    Movie(name: "Citizen Kane", director: "Orson Welles")
]

// 类型检查 is
var movieCount = 0
var songCount = 0
for item in library {
    if item is Movie {
        movieCount += 1
    } else if item is Song {
        songCount += 1
    }
}

// 类型转换 as?
for item in library {
    if let movie = item as? Movie {
        print("Movie: \(movie.name), dir. \(movie.director)")
    } else if let song = item as? Song {
        print("Song: \(song.name), by \(song.artist)")
    }
}

// ====================
// Any 和 AnyObject - Swift 1.0
// ====================
var things: [Any] = [0, 0.0, 42, 3.14159, "hello", (3.0, 5.0), Movie(name: "Ghostbusters", director: "Ivan Reitman")]

for thing in things {
    switch thing {
    case 0 as Int:
        print("zero as an Int")
    case 0 as Double:
        print("zero as a Double")
    case let someInt as Int:
        print("an integer value of \(someInt)")
    case let someDouble as Double where someDouble > 0:
        print("a positive double value of \(someDouble)")
    case is Double:
        print("some other double value that I don't want to print")
    case let someString as String:
        print("a string value of \"\(someString)\"")
    case let (x, y) as (Double, Double):
        print("an (x, y) point at \(x), \(y)")
    case let movie as Movie:
        print("a movie called \(movie.name)")
    default:
        print("something else")
    }
}
