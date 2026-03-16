// MARK: - 集合 (Set)
// Swift 集合是泛型集合，存储唯一值的无序集合

// ====================
// 创建集合 - Swift 1.0
// ====================
// 使用初始化器
var letters = Set<Character>()
letters.insert("a")
letters = []  // 类型仍然是 Set<Character>

// 使用数组字面量
var favoriteGenres: Set<String> = ["Rock", "Classical", "Hip hop"]
// 简写（元素类型可推断）
var favoriteGenres2: Set = ["Rock", "Classical", "Hip hop"]

// ====================
// 集合属性 - Swift 1.0
// ====================
print("I have \(favoriteGenres.count) favorite music genres.")

if favoriteGenres.isEmpty {
    print("Music? I don't like music.")
} else {
    print("I have particular music preferences.")
}

// ====================
// 添加和删除元素 - Swift 1.0
// ====================
// 插入
favoriteGenres.insert("Jazz")

// 删除（返回被删除的元素）
if let removedGenre = favoriteGenres.remove("Rock") {
    print("\(removedGenre)? I'm over it.")
} else {
    print("I never much cared for that.")
}

// 删除所有
favoriteGenres.removeAll()

// ====================
// 检查成员 - Swift 1.0
// ====================
favoriteGenres = ["Rock", "Classical", "Hip hop"]

if favoriteGenres.contains("Funk") {
    print("I get up on the good foot.")
} else {
    print("It's too funky in here.")
}

// ====================
// 遍历集合 - Swift 1.0
// ====================
for genre in favoriteGenres {
    print("\(genre)")
}

// 有序遍历
for genre in favoriteGenres.sorted() {
    print("\(genre)")
}

// ====================
// 集合操作 - Swift 1.0
// ====================
let a: Set = [1, 3, 5, 7, 9]
let b: Set = [0, 2, 4, 6, 8]
let c: Set = [2, 3, 5, 7]

// 并集（union）- 返回新集合
let union = a.union(b).sorted()
// [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]

// 交集（intersection）
let intersection = a.intersection(c).sorted()
// [3, 5, 7]

// 差集（subtracting）- 在 a 中但不在 c 中
let difference = a.subtracting(c).sorted()
// [1, 9]

// 对称差集（symmetricDifference）- 不同时在两个集合中的元素
let symmetricDiff = a.symmetricDifference(c).sorted()
// [0, 1, 2, 4, 6, 8, 9]

// ====================
// 集合关系判断 - Swift 1.0
// ====================
let houseAnimals: Set = ["🐶", "🐱"]
let farmAnimals: Set = ["🐮", "🐔", "🐑", "🐶", "🐱"]
let cityAnimals: Set = ["🐦", "🐭"]

// 相等
print(houseAnimals == farmAnimals)  // false

// 子集（isSubset）- a 的所有值都在 b 中
print(houseAnimals.isSubset(of: farmAnimals))  // true

// 超集（isSuperset）- b 包含 a 的所有值
print(farmAnimals.isSuperset(of: houseAnimals))  // true

// 严格子集/超集（不相等）
print(houseAnimals.isStrictSubset(of: farmAnimals))  // true

// 不相交（isDisjoint）- 没有共同元素
print(farmAnimals.isDisjoint(with: cityAnimals))  // true

// ====================
// 集合更新操作 - Swift 1.0
// ====================
var mySet: Set = [1, 2, 3]
let otherSet: Set = [3, 4, 5]

// 原地并集
mySet.formUnion(otherSet)  // mySet 变为 {1, 2, 3, 4, 5}

// 原地交集
mySet = [1, 2, 3, 4, 5]
mySet.formIntersection([2, 4, 6])  // mySet 变为 {2, 4}

// 原地差集
mySet = [1, 2, 3, 4, 5]
mySet.subtract([2, 4])  // mySet 变为 {1, 3, 5}

// 原地对称差集
mySet = [1, 2, 3]
mySet.formSymmetricDifference([2, 3, 4])  // mySet 变为 {1, 4}

// ====================
// 集合与数组转换 - Swift 1.0
// ====================
let array = [1, 2, 2, 3, 3, 3]
let uniqueSet = Set(array)  // 去重
let uniqueArray = Array(uniqueSet)  // 转回数组

// 保持顺序的去重 - Swift 4.0+
var seen = Set<Int>()
let orderedUnique = array.filter { seen.insert($0).inserted }

// ====================
// 集合的 Hashable 要求 - Swift 1.0
// ====================
// 集合元素必须遵循 Hashable 协议
// Swift 基本类型（Int, String, Double 等）都遵循 Hashable

// 自定义类型需要实现 Hashable
struct Person: Hashable {
    let id: Int
    let name: String

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Person, rhs: Person) -> Bool {
        return lhs.id == rhs.id
    }
}

var people: Set<Person> = []
people.insert(Person(id: 1, name: "Alice"))
people.insert(Person(id: 2, name: "Bob"))

// ====================
// 集合的高级用法 - Swift 4.0+
// ====================
let numbers: Set = [1, 2, 3, 4, 5]

// filter
let evenNumbers = numbers.filter { $0 % 2 == 0 }

// map
let doubled = numbers.map { $0 * 2 }

// compactMap（去除 nil）
let strings: Set = ["1", "2", "three"]
let validInts = strings.compactMap { Int($0) }  // Set: {1, 2}

// reduce
let sum = numbers.reduce(0, +)

// first(where:)
if let firstEven = numbers.first(where: { $0 % 2 == 0 }) {
    print("First even: \(firstEven)")
}
