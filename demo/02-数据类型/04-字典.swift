// MARK: - 字典 (Dictionary)
// Swift 字典是泛型集合，存储键值对的无序集合

// ====================
// 创建字典 - Swift 1.0
// ====================
// 使用初始化器
var namesOfIntegers: [Int: String] = [:]

// 使用字面量
var airports: [String: String] = ["YYZ": "Toronto Pearson", "DUB": "Dublin"]
// 或类型推断
var airports2 = ["YYZ": "Toronto Pearson", "DUB": "Dublin"]

// 空字典
var emptyDict: [String: Int] = [:]
var emptyDict2 = [String: Int]()

// ====================
// 字典属性 - Swift 1.0
// ====================
print("The airports dictionary has \(airports.count) items.")

if airports.isEmpty {
    print("The airports dictionary is empty.")
} else {
    print("The airports dictionary is not empty.")
}

// ====================
// 添加和更新元素 - Swift 1.0
// ====================
// 下标添加
airports["LHR"] = "London"
airports["LHR"] = "London Heathrow"  // 更新

// updateValue 方法（返回旧值）
// 1. 尝试把 "DUB" 对应的值改为 "Dublin Airport"
// 2. 如果之前 "DUB" 有值（比如 "Dublin"），if let 会成功解包并把 "Dublin" 赋给 oldValue
if let oldValue = airports.updateValue("Dublin Airport", forKey: "DUB") {
    // 只有当“更新”动作覆盖了某个旧数据时，才会执行这里
    print("The old value for DUB was \(oldValue).")
}

// ====================
// 访问元素 - Swift 1.0
// ====================
// 下标访问（返回可选值）
if let airportName = airports["DUB"] {
    print("Airport name is \(airportName).")
} else {
    print("The airport is not in the dictionary.")
}

// ====================
// 删除元素 - Swift 1.0
// ====================
// 设为 nil
airports["APL"] = "Apple International"
airports["APL"] = nil  // APL 已从字典中删除

// removeValue 方法（返回被删除的值）
if let removedValue = airports.removeValue(forKey: "DUB") {
    print("The removed airport's name is \(removedValue).")
}

// removeAll
airports.removeAll()

// ====================
// 遍历字典 - Swift 1.0
// ====================
airports = ["YYZ": "Toronto Pearson", "LHR": "London Heathrow"]

// 遍历键值对
for (airportCode, airportName) in airports {
    print("\(airportCode): \(airportName)")
}

// 只遍历键
for airportCode in airports.keys {
    print("Airport code: \(airportCode)")
}

// 只遍历值
for airportName in airports.values {
    print("Airport name: \(airportName)")
}

// 转换为数组
let airportCodes = [String](airports.keys)
let airportNames = [String](airports.values)

// ====================
// 字典方法 - Swift 1.0+
// ====================
var scores = ["Alice": 85, "Bob": 92, "Charlie": 78]

// map - 转换
let scoreDescriptions = scores.map { "\($0.key): \($0.value)" }
print("scoreDescriptions: \(scoreDescriptions)")
// ["Alice: 85", "Charlie: 78", "Bob: 92"]

// filter - 过滤(value 大于 85的)
let highScores = scores.filter { $0.value >= 85 }

// mapValues - 只转换值 - Swift 4.0
let gradeLetters = scores.mapValues { score -> String in
    switch score {
    case 90...100: return "A"
    case 80..<90: return "B"
    case 70..<80: return "C"
    default: return "F"
    }
}
print("处理值转换: \(gradeLetters)")

// compactMapValues - 去除 nil 值 - Swift 4.0
let stringScores = ["Alice": "85", "Bob": "invalid", "Charlie": "78"]
let validScores = stringScores.compactMapValues { Int($0) }
// ["Alice": 85, "Charlie": 78]

// merging - 合并字典 - Swift 4.0
let defaultScores = ["Alice": 0, "David": 0]
// 字典合并的“冲突解决方案”: { (current, _) in current }：保旧派。如果 Key 冲突，保留原有的值，忽略新值。
let merged = scores.merging(defaultScores) { (current, _) in current }
print("字典合并(保留旧值): \(merged)")
// 保留现有值，添加新键

// 批量更新 - Swift 4.0
let newScores = ["Alice": 90, "Eve": 88]
// { (_, new) in new }：立新派。如果 Key 冲突，用新来的值覆盖旧值。
scores.merge(newScores) { (_, new) in new }  // 更新或添加
print("字典合并(保留新值): \(scores)")

// ====================
// 字典默认值 - Swift 4.0
// ====================
let favoriteTVShows = ["Archer", "Batman", "Dexter", "Ascc"]
var favoriteCounts = [String: Int]()

// 使用 default 参数
for show in favoriteTVShows {
    // 提取首字符
    let character = String(show.first!)
    favoriteCounts[character, default: 0] += 1
    print("\(character): \(favoriteCounts[character, default: 0])")
}

// ====================
// 字典分组 - Swift 4.0
// ====================
let students = ["Kofi", "Abena", "Peter", "Kweku", "Akosua"]
// 这是一个强大的工厂构造函数。它接收一个数组，按照你给出的“规则”把它们分装到不同的“篮子”里。
// 规则：by: { $0.first! }（按首字母分组）。
let studentsByFirstLetter = Dictionary(grouping: students, by: { $0.first! })
// ["K": ["Kofi", "Kweku"], "A": ["Abena", "Akosua"], "P": ["Peter"]]

// ====================
// 有序字典 - Swift 3.0
// ====================
// 标准字典是无序的，如需保持插入顺序可使用
// 第三方库如 OrderedDictionary 或 Swift 5.9 的 OrderedDictionary

// ====================
// 字典比较 - Swift 1.0
// ====================
let dict1 = ["a": 1, "b": 2]
let dict2 = ["b": 2, "a": 1]  // 顺序不同
print(dict1 == dict2)  // true（内容相同即可）

// ====================
// 复杂键类型 - Swift 1.0
// ====================
// 字典的键必须遵循 Hashable 协议
struct Point: Hashable {
    let x: Int
    let y: Int
}

var pointDescriptions: [Point: String] = [:]
pointDescriptions[Point(x: 0, y: 0)] = "Origin"
pointDescriptions[Point(x: 1, y: 0)] = "Unit X"
for (point, desc) in pointDescriptions {
    print("point(x: \(point.x), y: \((point.y))):\(desc)")
}
