
import Foundation

final class UCCompressor {
    var threshold: Float = 0.5
    var ratio: Float = 4.0
    var makeupGain: Float = 1.0

    func process(_ input: Float) -> Float {
        let magnitude = abs(input)

        guard magnitude > threshold else {
            return input * makeupGain
        }

        let excess = magnitude - threshold
        let compressed = threshold + excess / max(ratio, 1.0)

        let result = input.sign == .minus
            ? -compressed
            : compressed

        return max(-1.0, min(1.0, result * makeupGain))
    }
}
