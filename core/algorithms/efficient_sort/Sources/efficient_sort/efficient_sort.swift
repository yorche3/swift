public enum EfficientSort {
    public static func quickSort(_ arr: inout [Int]?) -> [Int]? {
        return nil
    }

    public static func mergeSort(_ arr: [Int]?) -> [Int]? {
        return nil
    }

    public static func heapSort(_ arr: inout [Int]?) -> [Int]? {
        return nil
    }

    public static func redBlackTreeSort(_ arr: [Int]?) -> [Int]? {
        return nil
    }

    static func heapBuild(_ arr: inout [Int]) {}

    static func siftDown(_ arr: inout [Int], _ n: Int, _ root: Int) {}

    static func llrbInsert(_ node: RedBlackNode?, _ value: Int) -> RedBlackNode? {
        return nil
    }

    static func appendInOrder(_ node: RedBlackNode?, _ result: inout [Int]) {}
}

enum RedBlackColor {
    case red
    case black
}

final class RedBlackNode {
    let key: Int
    var count: Int
    var color: RedBlackColor
    var left: RedBlackNode?
    var right: RedBlackNode?

    init(_ value: Int) {
        key = value
        count = 1
        color = .red
        left = nil
        right = nil
    }
}
