
import Foundation

final class UCReverb {
    var mix: Float = 0.25
    var roomSize: Float = 0.75

    private var delayA = Array(repeating: Float.zero, count: 1499)
    private var delayB = Array(repeating: Float.zero, count: 1601)
    private var delayC = Array(repeating: Float.zero, count: 1867)

    private var indexA = 0
    private var indexB = 0
    private var indexC = 0

    func process(_ input: Float) -> Float {
        let feedback = min(max(roomSize, 0.0), 0.95)

        let a = delayA[indexA]
        let b = delayB[indexB]
        let c = delayC[indexC]

        let wet = (a + b + c) / 3.0

        delayA[indexA] = input + b * feedback
        delayB[indexB] = input + c * feedback
        delayC[indexC] = input + a * feedback

        indexA = (indexA + 1) % delayA.count
        indexB = (indexB + 1) % delayB.count
        indexC = (indexC + 1) % delayC.count

        let amount = min(max(mix, 0.0), 1.0)

        return input * (1.0 - amount) + wet * amount
    }

    func reset() {
        delayA = Array(repeating: 0, count: delayA.count)
        delayB = Array(repeating: 0, count: delayB.count)
        delayC = Array(repeating: 0, count: delayC.count)

        indexA = 0
        indexB = 0
        indexC = 0
    }
}
