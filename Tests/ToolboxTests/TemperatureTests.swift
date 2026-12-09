import Testing
@testable import Toolbox

@Suite struct TemperatureTests {
    @Test func conversions() {
        #expect(Temperature.celsius(100).inFahrenheit == 212)
        #expect(Temperature.fahrenheit(32).inCelsius == 0)
        #expect(abs(Temperature.kelvin(0).inCelsius + 273.15) < 1e-9)
        #expect(Temperature.celsius(0).inKelvin == 273.15)
    }

    @Test func feeling() {
        #expect(Temperature.celsius(-5).feeling == "freezing")
        #expect(Temperature.celsius(25).feeling == "warm")
    }
}
