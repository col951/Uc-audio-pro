



import AVFoundation
import AudioToolbox

final class UCAudioUnit: AUAudioUnit {

    private var inputBus: AUAudioUnitBus
    private var outputBus: AUAudioUnitBus

    private var inputBusArray: AUAudioUnitBusArray!
    private var outputBusArray: AUAudioUnitBusArray!

    private let leftEngine = UCAudioEngine()
    private let rightEngine = UCAudioEngine()

    private var storedParameterTree: AUParameterTree?

    override var parameterTree: AUParameterTree? {
        get { storedParameterTree }
        set { storedParameterTree = newValue }
    }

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

        setupParameters()
    }

    private func setupParameters() {

        let definitions: [(String, String, AUParameterAddress, AUValue, AUValue, AUValue)] = [
            ("bass", "Bass", 0, 0, 2, 1),
            ("outputGain", "Output Gain", 1, 0, 2, 1),
            ("threshold", "Compressor Threshold", 2, 0.01, 1, 0.5),
            ("ratio", "Compressor Ratio", 3, 1, 20, 4),
            ("eqBass", "EQ Bass", 4, 0, 2, 1),
            ("eqMid", "EQ Mid", 5, 0, 2, 1),
            ("eqTreble", "EQ Treble", 6, 0, 2, 1),
            ("reverbMix", "Reverb Mix", 7, 0, 1, 0.25),
            ("roomSize", "Reverb Room Size", 8, 0, 0.95, 0.75),
            ("echoMix", "Echo Mix", 9, 0, 1, 0.25),
            ("echoFeedback", "Echo Feedback", 10, 0, 0.85, 0.35)
        ]

        let parameters = definitions.map { item in

            let parameter = AUParameterTree.createParameter(
                withIdentifier: item.0,
                name: item.1,
                address: item.2,
                min: item.3,
                max: item.4,
                unit: .generic,
                unitName: nil,
                flags: [.flag_IsReadable, .flag_IsWritable],
                valueStrings: nil,
                dependentParameters: nil
            )

            parameter.value = item.5
            return parameter
        }

        let tree = AUParameterTree.createTree(
            withChildren: parameters
        )

        let left = leftEngine
        let right = rightEngine

        tree.implementorValueObserver = { parameter, value in

            switch parameter.address {

            case 0:
                left.bassAmount = value
                right.bassAmount = value

            case 1:
                left.outputGain = value
                right.outputGain = value

            case 2:
                left.compressionThreshold = value
                right.compressionThreshold = value

            case 3:
                left.compressionRatio = value
                right.compressionRatio = value

            case 4:
                left.eqBass = value
                right.eqBass = value

            case 5:
                left.eqMid = value
                right.eqMid = value

            case 6:
                left.eqTreble = value
                right.eqTreble = value

            case 7:
                left.reverbMix = value
                right.reverbMix = value

            case 8:
                left.reverbRoomSize = value
                right.reverbRoomSize = value

            case 9:
                left.echoMix = value
                right.echoMix = value

            case 10:
                left.echoFeedback = value
                right.echoFeedback = value

            default:
                break
            }
        }

        tree.implementorValueProvider = { parameter in
            return parameter.value
        }

        storedParameterTree = tree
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
