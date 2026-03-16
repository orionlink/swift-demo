// MARK: - 类型转换
// 类型转换用于检查实例的类型或将其视为超类或子类

// ====================
// 类型检查 - Swift 1.0
// ====================
// 使用 is 检查实例是否属于某个类型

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
    Movie(name: "卡萨布兰卡", director: "Michael Curtiz"),
    Song(name: "Blue Suede Shoes", artist: "Elvis Presley"),
    Movie(name: "公民凯恩", director: "Orson Welles"),
    Song(name: "The One And Only", artist: "Chesney Hawkes"),
    Song(name: "Never Gonna Give You Up", artist: "Rick Astley")
]

var movieCount = 0
var songCount = 0

for item in library {
    if item is Movie {
        movieCount += 1
    } else if item is Song {
        songCount += 1
    }
}

print("媒体库包含 \(movieCount) 部电影和 \(songCount) 首歌曲")

// ====================
// 向下转型 - Swift 1.0
// ====================
// 使用 as? 或 as! 将实例转换为子类类型

for item in library {
    // as? 返回可选值
    if let movie = item as? Movie {
        print("电影: \(movie.name)，导演: \(movie.director)")
    } else if let song = item as? Song {
        print("歌曲: \(song.name)，歌手: \(song.artist)")
    }
}

// as! 强制转换（如果不确定类型可能崩溃）
// let movie = library[0] as! Movie  // 确定是 Movie 才能这样用

// ====================
// Any 和 AnyObject - Swift 1.0
// ====================
// Any: 可以表示任何类型的实例
// AnyObject: 可以表示任何类类型的实例

var things: [Any] = []

things.append(0)
things.append(3.14159)
things.append("Hello")
things.append((3.0, 5.0))
things.append(Movie(name: "捉鬼敢死队", director: "Ivan Reitman"))
things.append({ (name: String) -> String in "你好, \(name)" })

for thing in things {
    switch thing {
    case let someInt as Int:
        print("整数值: \(someInt)")
    case let someDouble as Double where someDouble > 0:
        print("正双精度值: \(someDouble)")
    case let someString as String:
        print("字符串值: \(someString)")
    case let (x, y) as (Double, Double):
        print("坐标点: (\(x), \(y))")
    case let movie as Movie:
        print("电影: \(movie.name)")
    case let stringConverter as (String) -> String:
        print(stringConverter("Michael"))
    default:
        print("其他类型")
    }
}

// ====================
// 类型转换的实际应用 - Swift 1.0
// ====================

protocol Shape {
    var area: Double { get }
}

class Circle: Shape {
    var radius: Double
    init(radius: Double) { self.radius = radius }
    var area: Double { return Double.pi * radius * radius }
}

class Rectangle: Shape {
    var width: Double
    var height: Double
    init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }
    var area: Double { return width * height }
}

let shapes: [Shape] = [
    Circle(radius: 5),
    Rectangle(width: 10, height: 20),
    Circle(radius: 3)
]

for shape in shapes {
    if let circle = shape as? Circle {
        print("圆形半径: \(circle.radius)，面积: \(circle.area)")
    } else if let rect = shape as? Rectangle {
        print("矩形 \(rect.width) x \(rect.height)，面积: \(rect.area)")
    }
}

print("\n类型转换示例完成")
