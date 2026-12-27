
import AVFoundation
import AudioToolbox

final class UCAudioEngine {
    private var sampleRate: Double = 44100

    func process(
        input: UnsafePointer<Float>,
        output: UnsafeMutablePointer<Float>,
        frameCount: Int
    ) {
        for frame in 0..<frameCount {
            output[frame] = input[frame]
        }
    }
}
