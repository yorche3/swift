import XCTest
@testable import efficient_sort

private enum Fixtures {
    static let unorderedStandardInput = [12, 11, 13, 5, 6, 7]
    static let unorderedStandardOutput = [5, 6, 7, 11, 12, 13]
    static let duplicatesStandardInput = [4, 10, 3, 5, 1, 4]
    static let duplicatesStandardOutput = [1, 3, 4, 4, 5, 10]
    static let allEqualStandardInput = [5, 5, 5]
    static let allEqualStandardOutput = [5, 5, 5]
    static let ascendingStandardInput = [1, 2, 3, 4, 5]
    static let ascendingStandardOutput = [1, 2, 3, 4, 5]
    static let reverseStandardInput = [9, 8, 7, 6, 5, 4]
    static let reverseStandardOutput = [4, 5, 6, 7, 8, 9]
    static let oddSizeStandardInput = [3, 1, 2]
    static let oddSizeStandardOutput = [1, 2, 3]
    static let evenSizeStandardInput = [4, 2, 1, 3]
    static let evenSizeStandardOutput = [1, 2, 3, 4]
    static let negativesStandardInput = [0, -5, 7, -2, 3]
    static let negativesStandardOutput = [-5, -2, 0, 3, 7]
    static let twoDescendingStandardInput = [2, 1]
    static let twoDescendingStandardOutput = [1, 2]
    static let twoAscendingStandardInput = [1, 2]
    static let twoAscendingStandardOutput = [1, 2]
    static let twoEqualStandardInput = [1, 1]
    static let twoEqualStandardOutput = [1, 1]
    static let repeatedNegativesStandardInput = [-1, 0, -1]
    static let repeatedNegativesStandardOutput = [-1, -1, 0]
    static let singleStandardInput = [1]
    static let singleStandardOutput = [1]
    static let emptyStandardInput: [Int] = []
    static let emptyStandardOutput: [Int] = []
    static let zeroStandardInput = [0]
    static let negativeOneStandardInput = [-1]

    static let leftRotationInput = [1, 2]
    static let rightRotationInput = [3, 2, 1]
    static let combinedRotationInput = [3, 1, 2]
    static let propagationInput = [1, 2, 3, 4, 5, 6, 7]
    static let reversePropagationInput = [7, 6, 5, 4, 3, 2, 1]
    static let countsInput = [2, 2, 1, 3, 2]
}

private struct SortCase {
    let name: String
    let inputs: [[Int]]
    let outputs: [[Int]]
}

private let sortCases: [SortCase] = [
    SortCase(name: "unordered sequence", inputs: [Fixtures.unorderedStandardInput], outputs: [Fixtures.unorderedStandardOutput]),
    SortCase(name: "sequence with duplicates", inputs: [Fixtures.duplicatesStandardInput], outputs: [Fixtures.duplicatesStandardOutput]),
    SortCase(name: "all equal", inputs: [Fixtures.allEqualStandardInput], outputs: [Fixtures.allEqualStandardOutput]),
    SortCase(name: "ascending", inputs: [Fixtures.ascendingStandardInput], outputs: [Fixtures.ascendingStandardOutput]),
    SortCase(name: "reverse-ordered sequence", inputs: [Fixtures.reverseStandardInput], outputs: [Fixtures.reverseStandardOutput]),
    SortCase(name: "odd and even sized sequences",
             inputs: [Fixtures.oddSizeStandardInput, Fixtures.evenSizeStandardInput],
             outputs: [Fixtures.oddSizeStandardOutput, Fixtures.evenSizeStandardOutput]),
    SortCase(name: "sequence with negatives", inputs: [Fixtures.negativesStandardInput], outputs: [Fixtures.negativesStandardOutput]),
    SortCase(name: "two elements",
             inputs: [Fixtures.twoDescendingStandardInput, Fixtures.twoAscendingStandardInput, Fixtures.twoEqualStandardInput],
             outputs: [Fixtures.twoDescendingStandardOutput, Fixtures.twoAscendingStandardOutput, Fixtures.twoEqualStandardOutput]),
    SortCase(name: "repeated negatives", inputs: [Fixtures.repeatedNegativesStandardInput], outputs: [Fixtures.repeatedNegativesStandardOutput]),
    SortCase(name: "single element and empty",
             inputs: [Fixtures.singleStandardInput, Fixtures.emptyStandardInput],
             outputs: [Fixtures.singleStandardOutput, Fixtures.emptyStandardOutput]),
]

private func frequencies(_ values: [Int]) -> [Int: Int] {
    values.reduce(into: [:]) { $0[$1, default: 0] += 1 }
}

private func runInPlace(_ subject: String, _ sort: (inout [Int]?) -> [Int]?) {
    for testCase in sortCases {
        for (index, input) in testCase.inputs.enumerated() {
            let name = "\(subject) \(testCase.name) #\(index)"
            var working: [Int]? = input
            let result = sort(&working)
            XCTAssertEqual(result, testCase.outputs[index], "\(name) should return the sorted sequence")
            XCTAssertEqual(working, result, "\(name) should leave the input container sorted in place")
            XCTAssertEqual(frequencies(result ?? []), frequencies(input), "\(name) should preserve element frequencies")
        }
    }
    for (label, input) in [("empty", Fixtures.emptyStandardInput), ("zero", Fixtures.zeroStandardInput), ("negative one", Fixtures.negativeOneStandardInput)] {
        var present: [Int]? = input
        XCTAssertNotNil(sort(&present), "\(subject) present \(label) sequence should be distinct from absent")
    }
    var absent: [Int]? = nil
    XCTAssertNil(sort(&absent), "\(subject) absent input should return absent")
    XCTAssertNil(absent, "\(subject) absent input should remain absent")
}

private func runCopying(_ subject: String, _ sort: ([Int]?) -> [Int]?) {
    for testCase in sortCases {
        for (index, input) in testCase.inputs.enumerated() {
            let name = "\(subject) \(testCase.name) #\(index)"
            let original: [Int]? = input
            let result = sort(original)
            XCTAssertEqual(result, testCase.outputs[index], "\(name) should return the sorted sequence")
            XCTAssertEqual(original, input, "\(name) should not alter its input")
            XCTAssertEqual(frequencies(result ?? []), frequencies(input), "\(name) should preserve element frequencies")
        }
    }
    for (label, input) in [("empty", Fixtures.emptyStandardInput), ("zero", Fixtures.zeroStandardInput), ("negative one", Fixtures.negativeOneStandardInput)] {
        XCTAssertNotNil(sort(input), "\(subject) present \(label) sequence should be distinct from absent")
    }
    XCTAssertNil(sort(nil), "\(subject) absent input should return absent")
}

private func isHeap(_ values: [Int], active: Int) -> Bool {
    for parent in 0..<max(active / 2, 0) {
        for child in [2 * parent + 1, 2 * parent + 2] where child < active {
            if values[parent] < values[child] { return false }
        }
    }
    return true
}

private func checkHeapState(_ values: [Int], active: Int, _ name: String) {
    XCTAssertTrue(isHeap(values, active: active), "\(name) should keep parent >= children in the active prefix")
    XCTAssertEqual(Array(values[active...]), Array(values[active...]).sorted(), "\(name) should keep a sorted suffix")
    if active > 0, active < values.count {
        XCTAssertLessThanOrEqual(values[..<active].max()!, values[active], "\(name) should keep prefix <= suffix")
    }
}

private struct TreeStats {
    var blackHeight: Int
    var countSum: Int
    var valid: Bool
}

private func inspect(_ node: RedBlackNode?, low: Int?, high: Int?, _ name: String) -> TreeStats {
    guard let node else { return TreeStats(blackHeight: 1, countSum: 0, valid: true) }
    var valid = true
    if let low, node.key < low { valid = false }
    if let high, node.key > high { valid = false }
    if node.count <= 0 { valid = false }
    if node.color == .red {
        if node.left?.color == .red || node.right?.color == .red { valid = false }
    }
    if node.right?.color == .red { valid = false }
    let left = inspect(node.left, low: low, high: node.key, name)
    let right = inspect(node.right, low: node.key, high: nil, name)
    if left.blackHeight != right.blackHeight { valid = false }
    return TreeStats(
        blackHeight: left.blackHeight + (node.color == .black ? 1 : 0),
        countSum: left.countSum + right.countSum + node.count,
        valid: valid && left.valid && right.valid
    )
}

private func buildChecked(_ input: [Int], _ name: String) -> RedBlackNode? {
    var root: RedBlackNode? = nil
    for (index, value) in input.enumerated() {
        root = EfficientSort.llrbInsert(root, value)
        root?.color = .black
        let stats = inspect(root, low: nil, high: nil, name)
        XCTAssertEqual(root?.color, .black, "\(name) step \(index) should have a black root")
        XCTAssertTrue(stats.valid, "\(name) step \(index) should satisfy BST order, no red-red, no right-red, positive counts and equal black height")
        XCTAssertEqual(stats.countSum, index + 1, "\(name) step \(index) should have counts summing to the insertions")
    }
    return root
}

final class EfficientSortTests: XCTestCase {
    func testQuickSort() {
        runInPlace("quickSort") { EfficientSort.quickSort(&$0) }
    }

    func testMergeSort() {
        runCopying("mergeSort") { EfficientSort.mergeSort($0) }
    }

    func testHeapSort() {
        runInPlace("heapSort") { EfficientSort.heapSort(&$0) }
    }

    func testRedBlackTreeSort() {
        runCopying("redBlackTreeSort") { EfficientSort.redBlackTreeSort($0) }
    }

    func testHeapInvariants() {
        let inputs: [(String, [Int])] = [
            ("even size", Fixtures.unorderedStandardInput),
            ("odd size", Fixtures.negativesStandardInput),
            ("even size with duplicates", Fixtures.duplicatesStandardInput),
            ("four elements", Fixtures.evenSizeStandardInput),
        ]
        for (label, input) in inputs {
            let name = "heap \(label)"
            var values = input
            EfficientSort.heapBuild(&values)
            XCTAssertEqual(frequencies(values), frequencies(input), "\(name) build should preserve frequencies")
            checkHeapState(values, active: values.count, "\(name) after build")
            var active = values.count
            while active > 1 {
                active -= 1
                values.swapAt(0, active)
                EfficientSort.siftDown(&values, active, 0)
                checkHeapState(values, active: active, "\(name) after extraction to \(active)")
            }
            XCTAssertEqual(values, input.sorted(), "\(name) should end sorted")
        }
    }

    func testRedBlackInvariants() {
        let inputs: [(String, [Int])] = [
            ("left rotation", Fixtures.leftRotationInput),
            ("right rotation and colors", Fixtures.rightRotationInput),
            ("combined rotations", Fixtures.combinedRotationInput),
            ("propagation", Fixtures.propagationInput),
            ("reverse propagation", Fixtures.reversePropagationInput),
            ("counts", Fixtures.countsInput),
        ]
        for (label, input) in inputs {
            let name = "red-black \(label)"
            let root = buildChecked(input, name)
            var result: [Int] = []
            EfficientSort.appendInOrder(root, &result)
            XCTAssertEqual(result, input.sorted(), "\(name) should emit its keys in order")
        }
    }

    func testRedBlackShapes() {
        var root = buildChecked(Fixtures.leftRotationInput, "red-black left rotation shape")
        XCTAssertEqual(root?.key, 2, "left rotation should promote 2 to the root")
        XCTAssertEqual(root?.left?.key, 1, "left rotation should leave 1 as left child")
        XCTAssertEqual(root?.left?.color, .red, "left rotation should leave a red left child")
        XCTAssertNil(root?.right, "left rotation should leave no right child")

        root = buildChecked(Fixtures.rightRotationInput, "red-black right rotation shape")
        XCTAssertEqual(root?.key, 2, "right rotation should promote 2 to the root")
        XCTAssertEqual(root?.left?.color, .black, "color flip should blacken the left child")
        XCTAssertEqual(root?.right?.color, .black, "color flip should blacken the right child")

        root = buildChecked(Fixtures.countsInput, "red-black counts shape")
        var total = 0
        var pending: [RedBlackNode] = root.map { [$0] } ?? []
        while let node = pending.popLast() {
            if node.key == 2 { total = node.count }
            pending += [node.left, node.right].compactMap { $0 }
        }
        XCTAssertEqual(total, 3, "duplicate key 2 should have count 3")
    }
}
