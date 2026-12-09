import Testing
@testable import Toolbox

@Suite struct StackTests {
    @Test func pushPop() {
        var stack = Stack<Int>()
        #expect(stack.isEmpty)
        stack.push(1)
        stack.push(2)
        #expect(stack.count == 2)
        #expect(stack.top == 2)
        #expect(stack.pop() == 2)
        #expect(stack.pop() == 1)
        #expect(stack.pop() == nil)
    }

    @Test(arguments: ["()", "{[()]}", "a(b)c[d]"])
    func balanced(_ expression: String) {
        #expect(isBalanced(expression))
    }

    @Test(arguments: ["(", "(]", "{[}]", ")("])
    func unbalanced(_ expression: String) {
        #expect(!isBalanced(expression))
    }
}
