/// String helpers.
public enum StringUtils {
    /// True if the string reads the same backwards, ignoring case and non-alphanumerics.
    public static func isPalindrome(_ s: String) -> Bool {
        let cleaned = s.lowercased().filter { $0.isLetter || $0.isNumber }
        return cleaned == String(cleaned.reversed())
    }

    /// Counts the vowels in a string.
    public static func vowelCount(_ s: String) -> Int {
        s.lowercased().filter { "aeiouy".contains($0) }.count
    }

    /// Converts "hello world" to "Hello World".
    public static func titleCased(_ s: String) -> String {
        s.split(separator: " ", omittingEmptySubsequences: false)
            .map { $0.prefix(1).uppercased() + $0.dropFirst().lowercased() }
            .joined(separator: " ")
    }

    /// Converts "helloWorldFoo" to "hello_world_foo".
    public static func snakeCased(_ s: String) -> String {
        var out = ""
        for ch in s {
            if ch.isUppercase {
                if !out.isEmpty { out.append("_") }
                out.append(contentsOf: ch.lowercased())
            } else {
                out.append(ch)
            }
        }
        return out
    }

    /// Caesar cipher on ASCII letters.
    public static func caesar(_ s: String, shift: Int) -> String {
        let k = ((shift % 26) + 26) % 26
        return String(s.map { ch -> Character in
            guard let ascii = ch.asciiValue, ch.isLetter else { return ch }
            let base: UInt8 = ch.isUppercase ? 65 : 97
            return Character(UnicodeScalar((ascii - base + UInt8(k)) % 26 + base))
        })
    }
}
