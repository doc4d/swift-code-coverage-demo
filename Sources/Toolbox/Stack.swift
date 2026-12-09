/// A simple generic LIFO stack.
public struct Stack<Element> {
    private var storage: [Element] = []

    public init() {}

    public var isEmpty: Bool { storage.isEmpty }
    public var count: Int { storage.count }
    public var top: Element? { storage.last }

    public mutating func push(_ element: Element) { storage.append(element) }

    @discardableResult
    public mutating func pop() -> Element? { storage.popLast() }

    public mutating func removeAll() { storage.removeAll() }
}

/// Checks whether brackets in an expression are balanced, using `Stack`.
public func isBalanced(_ expression: String) -> Bool {
    let pairs: [Character: Character] = [")": "(", "]": "[", "}": "{"]
    var stack = Stack<Character>()
    for ch in expression {
        if "([{".contains(ch) {
            stack.push(ch)
        } else if let open = pairs[ch] {
            guard stack.pop() == open else { return false }
        }
    }
    return stack.isEmpty
}
