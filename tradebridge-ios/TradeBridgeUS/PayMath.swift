import Foundation

enum PayMath {
    static func weekly(rate: Double, regular: Double, overtime: Double, multiplier: Double) -> Double {
        func safe(_ number: Double, max upper: Double) -> Double {
            number.isFinite ? Swift.min(Swift.max(number, 0), upper) : 0
        }
        return safe(rate, max: 10_000) *
            (safe(regular, max: 168) + safe(overtime, max: 168) * safe(multiplier, max: 10))
    }
}
