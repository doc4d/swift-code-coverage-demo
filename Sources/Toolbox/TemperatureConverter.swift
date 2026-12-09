/// Temperature conversions between common scales.
public enum Temperature {
    case celsius(Double)
    case fahrenheit(Double)
    case kelvin(Double)

    public var inCelsius: Double {
        switch self {
        case .celsius(let c): return c
        case .fahrenheit(let f): return (f - 32) * 5 / 9
        case .kelvin(let k): return k - 273.15
        }
    }

    public var inFahrenheit: Double { inCelsius * 9 / 5 + 32 }
    public var inKelvin: Double { inCelsius + 273.15 }

    /// A human description of how it feels. Only partially tested on purpose.
    public var feeling: String {
        switch inCelsius {
        case ..<0:
            return "freezing"
        case 0..<10:
            return "cold"
        case 10..<20:
            return "mild"
        case 20..<30:
            return "warm"
        default:
            return "hot"
        }
    }
}
