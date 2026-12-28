import Foundation

@main
struct PayMathTests {
    static func main() {
        precondition(PayMath.weekly(rate: 30, regular: 40, overtime: 10, multiplier: 1.5) == 1650)
        precondition(PayMath.weekly(rate: 25, regular: 40, overtime: 0, multiplier: 1.5) == 1000)
        precondition(PayMath.weekly(rate: -30, regular: 40, overtime: 10, multiplier: 1.5) == 0)
        precondition(PayMath.weekly(rate: .infinity, regular: 40, overtime: 0, multiplier: 1) == 0)
        print("PayMath smoke tests passed")
    }
}
