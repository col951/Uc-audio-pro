


import AVFoundation
import AudioToolbox

final class UCAudioUnit: AUAudioUnit {

    private var inputBus: AUAudioUnitBus
    private var outputBus: AUAudioUnitBus

    private var inputBusArray: AUAudioUnitBusArray!
    private var outputBusArray: AUAudioUnitBusArray!

    private let leftEngine = UCAudioEngine()
    private let rightEngine = UCAudioEngine()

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

    override func reset() {
        leftEngine.reset()
        rightEngine.reset()
        super.reset()
    }

    override var internalRenderBlock: AUInternalRenderBlock {

        let left = leftEngine
        let right = rightEngine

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

            let status = pullInputBlock(
                actionFlags,
                timestamp,
                frameCount,
                0,
                outputData
            )

            guard status == noErr else {
                return status
            }

            let buffers = UnsafeMutableAudioBufferListPointer(outputData)

            guard buffers.count == 2 else {
                return kAudioUnitErr_FormatNotSupported
            }

            for channel in 0..<2 {

                guard
                    buffers[channel].mNumberChannels == 1,
                    let data = buffers[channel].mData
                else {
                    return kAudioUnitErr_FormatNotSupported
                }

                let samples = data.assumingMemoryBound(to: Float.self)

                if channel == 0 {
                    left.process(
                        input: samples,
                        output: samples,
                        frameCount: Int(frameCount)
                    )
                } else {
                    right.process(
                        input: samples,
                        output: samples,
                        frameCount: Int(frameCount)
                    )
                }
            }

            return noErr
        }
    }
}
