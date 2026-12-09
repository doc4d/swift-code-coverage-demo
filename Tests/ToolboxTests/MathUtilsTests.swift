import Testing
@testable import Toolbox

@Suite struct MathUtilsTests {
    @Test(arguments: [(12, 18, 6), (17, 5, 1), (0, 9, 9), (-24, 36, 12)])
    func gcd(a: Int, b: Int, expected: Int) {
        #expect(MathUtils.gcd(a, b) == expected)
    }

    @Test func lcm() {
        #expect(MathUtils.lcm(4, 6) == 12)
        #expect(MathUtils.lcm(0, 6) == 0)
    }

    @Test func primes() {
        let primes = (0...30).filter(MathUtils.isPrime)
        #expect(primes == [2, 3, 5, 7, 11, 13, 17, 19, 23, 29])
        #expect(MathUtils.isPrime(7919))
        #expect(!MathUtils.isPrime(7917))
    }

    @Test func fibonacci() {
        #expect(MathUtils.fibonacci(0) == [])
        #expect(MathUtils.fibonacci(1) == [0])
        #expect(MathUtils.fibonacci(8) == [0, 1, 1, 2, 3, 5, 8, 13])
    }

    @Test func factorial() {
        #expect(MathUtils.factorial(0) == 1)
        #expect(MathUtils.factorial(5) == 120)
        #expect(MathUtils.factorial(-1) == nil)
        #expect(MathUtils.factorial(100) == nil)
    }
}
