
import AVFoundation
import AudioToolbox

final class UCAudioEngine {
    private let tone = UCAudioDSP()
    private let compressor = UCCompressor()
    private let equalizer = UCEQ()
    private let reverb = UCReverb()
    private let echo = UCEcho()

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

    var reverbMix: Float {
        get { reverb.mix }
        set { reverb.mix = newValue }
    }

    var reverbRoomSize: Float {
        get { reverb.roomSize }
        set { reverb.roomSize = newValue }
    }

    var echoMix: Float {
        get { echo.mix }
        set { echo.mix = newValue }
    }

    var echoFeedback: Float {
        get { echo.feedback }
        set { echo.feedback = newValue }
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
            let compressed = compressor.process(bassSound)
            let echoed = echo.process(compressed)
            output[frame] = reverb.process(echoed)
        }
    }

    func reset() {
        tone.reset()
        equalizer.reset()
        reverb.reset()
        echo.reset()
    }
}
