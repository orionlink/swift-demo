// MARK: - TaskGroup 任务组
// Swift 结构化并发的核心

// ====================
// TaskGroup 基础 - Swift 5.5
// ====================
// 使用 withTaskGroup 创建任务组
func fetchAllImages() async -> [String] {
    let urls = ["img1.jpg", "img2.jpg", "img3.jpg", "img4.jpg"]

    return await withTaskGroup(of: String.self) { group in
        var results: [String] = []

        for url in urls {
            group.addTask {
                await fetchImage(url)
            }
        }

        // 收集结果
        for await result in group {
            results.append(result)
        }

        return results
    }
}

func fetchImage(_ url: String) async -> String {
    try? await Task.sleep(nanoseconds: 500_000_000)
    return "Loaded: \(url)"
}

// ====================
// 并行下载示例 - Swift 5.5
// ====================
struct DownloadResult {
    let url: String
    let success: Bool
}

func downloadAllFiles() async -> [DownloadResult] {
    let files = ["file1.txt", "file2.txt", "file3.txt"]

    return await withTaskGroup(of: DownloadResult.self) { group in
        for file in files {
            group.addTask {
                let success = await downloadFile(file)
                return DownloadResult(url: file, success: success)
            }
        }

        var results: [DownloadResult] = []
        for await result in group {
            results.append(result)
        }
        return results
    }
}

func downloadFile(_ file: String) async -> Bool {
    try? await Task.sleep(nanoseconds: 1_000_000_000)
    return true
}

// ====================
// 带返回值的 TaskGroup - Swift 5.5
// ====================
func processInParallel() async -> Int {
    await withTaskGroup(of: Int.self) { group in
        for i in 1...10 {
            group.addTask {
                // 并行处理
                return i * i
            }
        }

        var sum = 0
        for await result in group {
            sum += result
        }
        return sum
    }
}

// ====================
// ThrowingTaskGroup - Swift 5.5
// ====================
// 可以抛出错误的任务组
enum FetchError: Error {
    case emptyURL
    case networkError
}

func fetchWithThrowing() async throws -> [String] {
    let urls = ["url1", "url2", "url3"]

    return try await withThrowingTaskGroup(of: String.self) { group in
        for url in urls {
            group.addTask {
                try await fetchWithError(url)
            }
        }

        var results: [String] = []
        for try await result in group {
            results.append(result)
        }
        return results
    }
}

func fetchWithError(_ url: String) async throws -> String {
    if url.isEmpty {
        throw FetchError.emptyURL
    }
    return "Data from \(url)"
}

// ====================
// 取消任务组 - Swift 5.5
// ====================
func cancellableFetch() async {
    await withTaskGroup(of: Void.self) { group in
        for i in 1...100 {
            // 检查父任务是否被取消
            if Task.isCancelled {
                group.cancelAll()
                break
            }

            group.addTask {
                try? await Task.sleep(nanoseconds: 100_000_000)
                print("处理项目 \(i)")
            }
        }
    }
}

// ====================
// 任务优先级 - Swift 5.5
// ====================
func priorityTasks() async {
    await withTaskGroup(of: String.self) { group in
        // 高优先级任务
        group.addTask(priority: .high) {
            return await criticalTask()
        }

        // 后台优先级任务
        group.addTask(priority: .background) {
            return await backgroundTask()
        }

        // 默认优先级
        group.addTask {
            return await normalTask()
        }

        for await result in group {
            print(result)
        }
    }
}

func criticalTask() async -> String {
    return "Critical done"
}

func backgroundTask() async -> String {
    return "Background done"
}

func normalTask() async -> String {
    return "Normal done"
}

// ====================
// 嵌套任务组 - Swift 5.5
// ====================
func nestedTaskGroups() async {
    await withTaskGroup(of: Void.self) { outerGroup in
        for section in 1...3 {
            outerGroup.addTask {
                await withTaskGroup(of: Void.self) { innerGroup in
                    for item in 1...5 {
                        innerGroup.addTask {
                            print("Section \(section), Item \(item)")
                        }
                    }
                }
            }
        }
    }
}

// ====================
// 限制并发数 - Swift 5.5
// ====================
func limitedConcurrency() async {
    let items = Array(1...100)
    let maxConcurrent = 5

    await withTaskGroup(of: Void.self) { group in
        var iterator = items.makeIterator()

        // 初始添加 maxConcurrent 个任务
        for _ in 0..<maxConcurrent {
            if let item = iterator.next() {
                group.addTask {
                    await processItem(item)
                }
            }
        }

        // 当一个任务完成，添加下一个
        for await _ in group {
            if let item = iterator.next() {
                group.addTask {
                    await processItem(item)
                }
            }
        }
    }
}

func processItem(_ item: Int) async {
    try? await Task.sleep(nanoseconds: 100_000_000)
    print("Processed: \(item)")
}

// ====================
// TaskGroup 结果收集顺序 - Swift 5.5
// ====================
// 结果按完成顺序返回，不是添加顺序
func unorderedResults() async {
    let results = await withTaskGroup(of: Int.self) { group in
        for i in 1...5 {
            group.addTask {
                // 随机延迟模拟不同完成时间
                let delay = UInt64.random(in: 100_000_000...1_000_000_000)
                try? await Task.sleep(nanoseconds: delay)
                return i
            }
        }

        var collected: [Int] = []
        for await result in group {
            collected.append(result)
            print("收到: \(result)")  // 可能是乱序的
        }
        return collected
    }

    print("结果: \(results)")
}

// ====================
// DiscardingTaskGroup - Swift 5.9
// ====================
// 不收集结果的任务组
func discardingGroup() async {
    await withDiscardingTaskGroup { group in
        for i in 1...10 {
            group.addTask {
                print("处理 \(i)")
            }
        }
    }
    // 所有任务完成后继续
}

// ====================
// Swift 6.0 任务组改进
// ====================
// 更好的任务嵌套检测
// 更严格的数据竞争检查
