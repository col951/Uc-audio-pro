
import Foundation

final class UCEcho {
    var mix: Float = 0.25
    var feedback: Float = 0.35

    private var buffer = Array(repeating: Float.zero, count: 24000)
    private var index = 0

    func process(_ input: Float) -> Float {
        let delayed = buffer[index]

        let safeFeedback = min(max(feedback, 0), 0.85)
        let safeMix = min(max(mix, 0), 1)

        buffer[index] = input + delayed * safeFeedback

        index = (index + 1) % buffer.count

        return input * (1 - safeMix) + delayed * safeMix
    }

    func reset() {
        buffer = Array(repeating: 0, count: buffer.count)
        index = 0
    }
}
