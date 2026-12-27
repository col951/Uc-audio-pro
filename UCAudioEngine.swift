
import AVFoundation
import AudioToolbox

final class UCAudioEngine {
    private let tone = UCAudioDSP()
    private let compressor = UCCompressor()
    private let equalizer = UCEQ()

    var bassAmount: Float {
        get { tone.bassAmount }
        set { tone.bassAmount = newValue }
    }

    var outputGain: Float {
        get { tone.outputGain }
        set { tone.outputGain = newValue }
    }

    var compressionThreshold: Float {
        get { compressor.threshold }
        set { compressor.threshold = max(0.01, min(1.0, newValue)) }
    }

    var compressionRatio: Float {
        get { compressor.ratio }
        set { compressor.ratio = max(1.0, min(20.0, newValue)) }
    }

    var eqBass: Float {
        get { equalizer.bass }
        set { equalizer.bass = newValue }
    }

    var eqMid: Float {
        get { equalizer.mid }
        set { equalizer.mid = newValue }
    }

    var eqTreble: Float {
        get { equalizer.treble }
        set { equalizer.treble = newValue }
    }

    func process(
        input: UnsafePointer<Float>,
        output: UnsafeMutablePointer<Float>,
        frameCount: Int
    ) {
        guard frameCount > 0 else { return }

        for frame in 0..<frameCount {
            let eqSound = equalizer.process(input[frame])
            let bassSound = tone.process(eqSound)
            output[frame] = compressor.process(bassSound)
        }
    }

    func reset() {
        tone.reset()
        equalizer.reset()
    }
}
