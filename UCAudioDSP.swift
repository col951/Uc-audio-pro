
import Foundation

final class UCAudioDSP {
    var bassAmount: Float = 1.0
    var outputGain: Float = 1.0

    private var lowState: Float = 0

    func process(_ input: Float) -> Float {
        let cutoff: Float = 0.08

        lowState += cutoff * (input - lowState)

        let bass = lowState * (bassAmount - 1.0)
        let result = (input + bass) * outputGain

        return max(-1.0, min(1.0, result))
    }

    func reset() {
        lowState = 0
    }
}
