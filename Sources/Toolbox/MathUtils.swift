/// A handful of classic integer algorithms.
public enum MathUtils {
    /// Greatest common divisor (Euclid).
    public static func gcd(_ a: Int, _ b: Int) -> Int {
        var (x, y) = (abs(a), abs(b))
        while y != 0 { (x, y) = (y, x % y) }
        return x
    }

    /// Least common multiple.
    public static func lcm(_ a: Int, _ b: Int) -> Int {
        guard a != 0, b != 0 else { return 0 }
        return abs(a / gcd(a, b) * b)
    }

    /// Returns true when `n` is a prime number.
    public static func isPrime(_ n: Int) -> Bool {
        if n < 2 { return false }
        if n < 4 { return true }
        if n % 2 == 0 || n % 3 == 0 { return false }
        var i = 5
        while i * i <= n {
            if n % i == 0 || n % (i + 2) == 0 { return false }
            i += 6
        }
        return true
    }

    /// The first `count` Fibonacci numbers.
    public static func fibonacci(_ count: Int) -> [Int] {
        guard count > 0 else { return [] }
        guard count > 1 else { return [0] }
        var seq = [0, 1]
        while seq.count < count { seq.append(seq[seq.count - 1] + seq[seq.count - 2]) }
        return seq
    }

    /// n! — returns nil on overflow.
    public static func factorial(_ n: Int) -> Int? {
        guard n >= 0 else { return nil }
        var result = 1
        for i in stride(from: 2, through: n, by: 1) {
            let (value, overflow) = result.multipliedReportingOverflow(by: i)
            if overflow { return nil }
            result = value
        }
        return result
    }
}
