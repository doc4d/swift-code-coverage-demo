import Testing
@testable import Toolbox

@Suite struct StringUtilsTests {
    @Test func palindrome() {
        #expect(StringUtils.isPalindrome("A man, a plan, a canal: Panama"))
        #expect(!StringUtils.isPalindrome("Swift"))
    }

    @Test func vowels() {
        #expect(StringUtils.vowelCount("Hello World") == 3)
    }

    @Test func titleCase() {
        #expect(StringUtils.titleCased("hello wORLD") == "Hello World")
    }

    @Test func caesar() {
        #expect(StringUtils.caesar("Hello, World", shift: 3) == "Khoor, Zruog")
        #expect(StringUtils.caesar("Khoor", shift: -3) == "Hello")
    }
    // snakeCased(_:) is intentionally not tested.
}
