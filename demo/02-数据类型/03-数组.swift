// MARK: - 数组 (Array)
// Swift 数组是泛型集合，存储相同类型的有序元素

// ====================
// 创建数组 - Swift 1.0
// ====================
// 使用字面量
var someInts: [Int] = []
someInts.append(3)
someInts = []  // 类型仍然是 [Int]

// 使用初始化器
var threeDoubles = Array(repeating: 0.0, count: 3)
// [0.0, 0.0, 0.0]

// 两个数组相加
var anotherThreeDoubles = Array(repeating: 2.5, count: 3)
var sixDoubles = threeDoubles + anotherThreeDoubles
// [0.0, 0.0, 0.0, 2.5, 2.5, 2.5]

// 使用字面量创建
var shoppingList: [String] = ["Eggs", "Milk"]
// 或简写（类型推断）
var shoppingList2 = ["Eggs", "Milk"]

// ====================
// 数组属性 - Swift 1.0
// ====================
print("shoppingList has \(shoppingList.count) items") // 2
if shoppingList.isEmpty {
    print("The shopping list is empty.")
} else {
    print("The shopping list is not empty.")
}

// ====================
// 添加元素 - Swift 1.0
// ====================
// append 方法
shoppingList.append("Flour")
// shoppingList 现在是 ["Eggs", "Milk", "Flour"]

// += 运算符
shoppingList += ["Baking Powder"]
// shoppingList 现在是 ["Eggs", "Milk", "Flour", "Baking Powder"]
shoppingList += ["Chocolate Spread", "Cheese", "Butter"]
// shoppingList 现在是 ["Eggs", "Milk", "Flour", "Baking Powder", "Chocolate Spread", "Cheese", "Butter"]

// 下标添加（指定位置）
shoppingList.insert("Maple Syrup", at: 0)
// shoppingList 现在是 ["Maple Syrup", "Eggs", "Milk", "Flour", "Baking Powder", "Chocolate Spread", "Cheese", "Butter"]

// ====================
// 访问和修改元素 - Swift 1.0
// ====================
// 下标访问
var firstItem = shoppingList[0]
print(firstItem)  // "Maple Syrup"

// 修改
shoppingList[0] = "Six eggs"
// shoppingList 现在是 ["Six eggs", "Eggs", "Milk", "Flour", "Baking Powder", "Chocolate Spread", "Cheese", "Butter"]
print(shoppingList[0])  // "Six eggs"

// 范围修改
shoppingList[4...6] = ["Bananas", "Apples"]
print("范围修改: \(shoppingList)")
// shoppingList 现在是 ["Six eggs", "Eggs", "Milk", "Flour", "Bananas", "Apples", "Butter"]
// 替换索引 4、5、6 的元素

// 注意：不能用下标在末尾添加新元素
// shoppingList[shoppingList.count] = "Salt"  // ❌ 运行时错误

// ====================
// 删除元素 - Swift 1.0
// ====================
// 删除指定位置
let mapleSyrup = shoppingList.remove(at: 0)
// 删除第一个元素，后面的元素前移

// 删除最后一个
let apples = shoppingList.removeLast()

// 删除第一个
let first = shoppingList.removeFirst()

// 删除所有
shoppingList.removeAll()

// 删除保持容量
shoppingList.removeAll(keepingCapacity: true)

// ====================
// 遍历数组 - Swift 1.0
// ====================
shoppingList = ["Eggs", "Milk", "Flour"]

// for-in 循环
for item in shoppingList {
    print(item)
}

// 同时获取索引和值 - Swift 1.0
for (index, value) in shoppingList.enumerated() {
    print("Item \(index + 1): \(value)")
}

// ====================
// 数组方法 - Swift 1.0+
// ====================
var numbers = [1, 2, 3, 4, 5]

// 排序
let sorted = numbers.sorted()  // 返回新数组
numbers.sort()                 // 原地排序
numbers.sort(by: >)            // 降序
print("降序: \(numbers)")
// 降序: [5, 4, 3, 2, 1]

// 反转
let reversed = numbers.reversed()  // 返回 ReversedCollection
print("反转: \(reversed)")
// 反转: ReversedCollection<Array<Int>>(_base: [5, 4, 3, 2, 1])
// 注意：reversed() 返回一个视图，不会创建新数组
for num in numbers.reversed() {
    print(num, terminator: "") // 这里会正常按反序打印，且没有额外的内存开销
}
print() // 换行

// 随机打乱 - Swift 4.2
numbers.shuffle()              // 原地打乱
let shuffled = numbers.shuffled()  // 返回新数组
print("随机打乱: \(shuffled)")


// 过滤
let evenNumbers = numbers.filter { $0 % 2 == 0 }
print("过滤: \(evenNumbers)")

// 映射
let doubled = numbers.map { $0 * 2 }
print("映射: \(doubled)")

// 紧凑映射（去除 nil）- Swift 4.1
let strings = ["1", "2", "three", "4"]
let validNumbers = strings.compactMap { Int($0) }  // [1, 2, 4]
print("紧凑映射: \(validNumbers)")

// 扁平映射(二维转一维) - Swift 1.0
let nestedArrays = [[1, 2], [3, 4], [5, 6]]
let flattened = nestedArrays.flatMap { $0 }  // [1, 2, 3, 4, 5, 6]
print("扁平映射: \(flattened)")
// 归约
let sum = numbers.reduce(0, +)  // 所有元素求和
let product = numbers.reduce(1, *)  // 所有元素求积
print("归约求和: \(sum), 归约求积: \(product)")

// 查找
if let firstEven = numbers.first(where: { $0 % 2 == 0 }) {
    print("First even: \(firstEven)")
}

// 检查是否包含
print(numbers.contains(3))  // true

// 查找索引（找到第一个值为 3 的元素）
if let index = numbers.firstIndex(of: 3) {
    print("Found 3 at index \(index)")
}

// ====================
// 数组切片 - Swift 1.0
// ====================
let fullArray = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
let slice = fullArray[3..<7]  // ArraySlice: [4, 5, 6, 7]
// 注意：切片共享原数组的存储

// ====================
// 解构赋值 - Swift 1.0
// ====================
let coordinates = [10.0, 20.0, 30.0]
let (x, y, z) = (coordinates[0], coordinates[1], coordinates[2])

// ====================
// 条件赋值 - Swift 5.9
// ====================
// if let 和 guard let 也适用于数组
if let first = numbers.first {
    print("First element: \(first)")
}

// ====================
// 类型擦除数组 - Swift 1.0
// ====================
// Any 数组
var anyArray: [Any] = [1, "hello", 3.14, true]

// 需要类型转换
// as?：尝试转换，失败返回 nil
if let intValue = anyArray[0] as? Int {
    print("Integer: \(intValue)")
}
