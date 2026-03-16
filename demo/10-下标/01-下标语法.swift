// MARK: - 下标语法
// 下标允许通过索引访问对象中的元素

// ====================
// 下标基础 - Swift 1.0
// ====================
// 使用 subscript 关键字定义下标

/// 乘法表 - 演示基本下标
struct TimesTable {
    /// 乘数
    let multiplier: Int

    /// 下标 - 返回乘法结果
    /// subscript(index: Int) -> Int { ... }
    subscript(index: Int) -> Int {
        return multiplier * index
    }
}

let threeTimesTable = TimesTable(multiplier: 3)
print("3 × 6 = \(threeTimesTable[6])")  // 18
print("3 × 10 = \(threeTimesTable[10])")  // 30

// ====================
// 下标语法详解 - Swift 1.0
// ====================
/*
 下标语法：
 subscript(参数列表) -> 返回类型 {
     get {
         // 返回值
     }
     set(newValue) {
         // 设置值（可选）
     }
 }

 - 只读下标可以省略 get 关键字
 - newValue 是默认的参数名
 - 下标可以有多个参数
 - 下标可以是泛型的
 */

// ====================
// 可读写下标 - Swift 1.0
// ====================
struct Matrix {
    /// 行数
    let rows: Int
    /// 列数
    let columns: Int
    /// 数据网格
    var grid: [Double]

    /// 初始化器
    init(rows: Int, columns: Int) {
        self.rows = rows
        self.columns = columns
        grid = Array(repeating: 0.0, count: rows * columns)
    }

    /// 检查索引是否有效
    func indexIsValid(row: Int, column: Int) -> Bool {
        return row >= 0 && row < rows && column >= 0 && column < columns
    }

    /// 双参数下标 - 获取/设置矩阵元素
    subscript(row: Int, column: Int) -> Double {
        get {
            assert(indexIsValid(row: row, column: column), "索引越界")
            return grid[(row * columns) + column]
        }
        set {
            assert(indexIsValid(row: row, column: column), "索引越界")
            grid[(row * columns) + column] = newValue
        }
    }
}

var matrix = Matrix(rows: 2, columns: 2)
matrix[0, 0] = 1.0
matrix[0, 1] = 2.0
matrix[1, 0] = 3.0
matrix[1, 1] = 4.0

print("矩阵 [0,0]: \(matrix[0, 0])")  // 1.0
print("矩阵 [1,1]: \(matrix[1, 1])")  // 4.0

// ====================
// 只读下标 - Swift 1.0
// ====================
// 省略 get 关键字的只读下标

struct DaysOfWeek {
    let days = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]

    /// 只读下标 - 根据数字获取星期
    subscript(index: Int) -> String {
        guard index >= 0 && index < days.count else {
            return "无效的日期"
        }
        return days[index]
    }
}

let week = DaysOfWeek()
print("第 1 天是: \(week[1])")  // 周一
print("第 6 天是: \(week[6])")  // 周六

// ====================
// 多参数下标 - Swift 1.0
// ====================
struct Dictionary2D<Key1: Hashable, Key2: Hashable, Value> {
    private var storage: [Key1: [Key2: Value]] = [:]

    /// 双键下标
    subscript(key1: Key1, key2: Key2) -> Value? {
        get {
            return storage[key1]?[key2]
        }
        set {
            if storage[key1] == nil {
                storage[key1] = [:]
            }
            storage[key1]?[key2] = newValue
        }
    }

    /// 移除值
    mutating func removeValue(key1: Key1, key2: Key2) {
        storage[key1]?.removeValue(forKey: key2)
        if storage[key1]?.isEmpty == true {
            storage.removeValue(forKey: key1)
        }
    }
}

var dict2D = Dictionary2D<String, String, Int>()
dict2D["一月", "第一周"] = 1
dict2D["一月", "第二周"] = 2
dict2D["二月", "第一周"] = 3

print("一月第一周: \(dict2D["一月", "第一周"] ?? 0)")  // 1
print("二月第一周: \(dict2D["二月", "第一周"] ?? 0)")  // 3
print("二月第二周: \(dict2D["二月", "第二周"] ?? 0)")  // 0

// ====================
// 带外部参数名的下标 - Swift 1.0
// ====================
struct Grid2D {
    var data: [[Int]]

    /// 带外部参数名的下标
    subscript(row row: Int, col col: Int) -> Int {
        get {
            return data[row][col]
        }
        set {
            data[row][col] = newValue
        }
    }

    /// 简化写法
    subscript(at point: (Int, Int)) -> Int {
        get {
            return data[point.0][point.1]
        }
        set {
            data[point.0][point.1] = newValue
        }
    }
}

var grid = Grid2D(data: [[1, 2, 3], [4, 5, 6], [7, 8, 9]])
print("位置 (1,1): \(grid[row: 1, col: 1])")  // 5
print("点 (2,2): \(grid[at: (2, 2)])")  // 9

// ====================
// 静态下标 - Swift 5.1
// ====================
// 类型下标，通过类型访问
enum Direction {
    case north, south, east, west

    /// 静态下标 - 通过数字获取方向
    static subscript(index: Int) -> Direction? {
        switch index {
        case 0: return .north
        case 1: return .south
        case 2: return .east
        case 3: return .west
        default: return nil
        }
    }

    /// 通过方向获取数字
    static subscript(direction: Direction) -> Int {
        switch direction {
        case .north: return 0
        case .south: return 1
        case .east: return 2
        case .west: return 3
        }
    }
}

if let dir = Direction[2] {
    print("方向 2 是: \(dir)")  // east
}
print("北方的数字是: \(Direction[.north])")  // 0

// ====================
// 泛型下标 - Swift 1.0
// ====================
struct Container<T> {
    var items: [T]

    /// 泛型下标 - 接受 Sequence 类型的索引
    subscript<Indices: Sequence>(indices: Indices) -> [T]
        where Indices.Element == Int {
        var result: [T] = []
        for index in indices {
            if index >= 0 && index < items.count {
                result.append(items[index])
            }
        }
        return result
    }

    /// 单个元素下标
    subscript(index: Int) -> T {
        get {
            return items[index]
        }
        set {
            items[index] = newValue
        }
    }
}

var container = Container(items: [1, 2, 3, 4, 5])
print("索引 0, 2, 4: \(container[[0, 2, 4]])")  // [1, 3, 5]
print("范围 1...3: \(container[1...3])")  // [2, 3, 4]

// ====================
// 动态成员查找下标 - Swift 4.2
// ====================
// @dynamicMemberLookup 允许使用点语法访问
@dynamicMemberLookup
struct DynamicStruct {
    private var values: [String: Any] = [:]

    /// 动态成员下标
    subscript(dynamicMember member: String) -> Any? {
        get {
            return values[member]
        }
        set {
            values[member] = newValue
        }
    }

    /// 设置值
    mutating func set(_ value: Any, forKey key: String) {
        values[key] = value
    }
}

var dynamic = DynamicStruct()
dynamic.name = "张三"
dynamic.age = 25
print("姓名: \(dynamic.name ?? "")")  // 张三
print("年龄: \(dynamic.age ?? 0)")  // 25

// ====================
// 下标重载 - Swift 1.0
// ====================
// 可以定义多个不同参数类型的下标

struct MultiIndexContainer {
    var items: [String]

    /// 整数索引下标
    subscript(index: Int) -> String {
        return items[index]
    }

    /// 范围下标
    subscript(range: Range<Int>) -> [String] {
        return Array(items[range])
    }

    /// 字符串键下标
    subscript(key: String) -> Int? {
        return items.firstIndex(of: key)
    }
}

let container2 = MultiIndexContainer(items: ["苹果", "香蕉", "橙子"])
print("索引 1: \(container2[1])")  // 香蕉
print("范围 0..<2: \(container2[0..<2])")  // ["苹果", "香蕉"]
print("香蕉的位置: \(container2["香蕉"] ?? -1)")  // 1

// ====================
// 类的下标 - Swift 1.0
// ====================
class OrderedSet {
    private var items: [String] = []

    /// 获取数量
    var count: Int {
        return items.count
    }

    /// 下标
    subscript(index: Int) -> String {
        get {
            return items[index]
        }
        set {
            if index >= 0 && index < items.count {
                items[index] = newValue
            }
        }
    }

    /// 添加元素
    func add(_ item: String) {
        if !items.contains(item) {
            items.append(item)
        }
    }

    /// 移除元素
    func remove(at index: Int) {
        items.remove(at: index)
    }
}

let orderedSet = OrderedSet()
orderedSet.add("第一")
orderedSet.add("第二")
orderedSet.add("第三")
print("第一个元素: \(orderedSet[0])")  // 第一
