
import Foundation

final class UCEQ {
    var bass: Float = 1.0
    var mid: Float = 1.0
    var treble: Float = 1.0

    private var lowState: Float = 0
    private var highState: Float = 0

    func process(_ input: Float) -> Float {
        lowState += 0.08 * (input - lowState)
        highState += 0.7 * (input - highState)

        let low = lowState
        let high = input - highState
        let middle = input - low - high

        let output =
            low * bass +
            middle * mid +
            high * treble

        return max(-1.0, min(1.0, output))
    }

    func reset() {
        lowState = 0
        highState = 0
    }
}
