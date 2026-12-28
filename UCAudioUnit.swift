
import AVFoundation
import AudioToolbox

final class UCAudioUnit: AUAudioUnit {

    private var inputBus: AUAudioUnitBus
    private var outputBus: AUAudioUnitBus

    private var inputBusArray: AUAudioUnitBusArray!
    private var outputBusArray: AUAudioUnitBusArray!

    override var inputBusses: AUAudioUnitBusArray {
        inputBusArray
    }

    override var outputBusses: AUAudioUnitBusArray {
        outputBusArray
    }

    override var canProcessInPlace: Bool {
        true
    }

    override init(
        componentDescription: AudioComponentDescription,
        options: AudioComponentInstantiationOptions
    ) throws {

        let format = AVAudioFormat(
            standardFormatWithSampleRate: 44100,
            channels: 2
        )!

        inputBus = try AUAudioUnitBus(format: format)
        outputBus = try AUAudioUnitBus(format: format)

        try super.init(
            componentDescription: componentDescription,
            options: options
        )

        inputBusArray = AUAudioUnitBusArray(
            owner: self,
            busType: .input,
            busses: [inputBus]
        )

        outputBusArray = AUAudioUnitBusArray(
            owner: self,
            busType: .output,
            busses: [outputBus]
        )
    }

    override var internalRenderBlock: AUInternalRenderBlock? {

        return {
            actionFlags,
            timestamp,
            frameCount,
            outputBusNumber,
            outputData,
            realtimeEventListHead,
            pullInputBlock in

            guard let pullInputBlock = pullInputBlock else {
                return kAudioUnitErr_NoConnection
            }

            return pullInputBlock(
                actionFlags,
                timestamp,
                frameCount,
                0,
                outputData
            )
        }
    }
}
