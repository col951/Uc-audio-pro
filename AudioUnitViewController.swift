


import UIKit
import AudioToolbox
import CoreAudioKit

final class AudioUnitViewController: AUViewController, AUAudioUnitFactory {

    private var audioUnit: AUAudioUnit?
    private var controls: [AUParameterAddress: UISlider] = [:]

    private let parameterInfo: [(AUParameterAddress, String, Float, Float)] = [
        (0, "BASS", 0, 2),
        (1, "OUTPUT", 0, 2),
        (2, "COMPRESSOR THRESHOLD", 0.01, 1),
        (3, "COMPRESSOR RATIO", 1, 20),
        (4, "EQ BASS", 0, 2),
        (5, "EQ MID", 0, 2),
        (6, "EQ TREBLE", 0, 2),
        (7, "REVERB MIX", 0, 1),
        (8, "ROOM SIZE", 0, 0.95),
        (9, "ECHO MIX", 0, 1),
        (10, "ECHO FEEDBACK", 0, 0.85)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor(
            red: 0.035,
            green: 0.045,
            blue: 0.075,
            alpha: 1
        )

        buildInterface()
    }

    private func buildInterface() {

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel()
        title.text = "UC AUDIO PRO"
        title.textColor = .white
        title.font = .boldSystemFont(ofSize: 30)
        title.textAlignment = .center

        let subtitle = UILabel()
        subtitle.text = "PROFESSIONAL AUDIO PROCESSOR"
        subtitle.textColor = .systemTeal
        subtitle.font = .systemFont(ofSize: 12, weight: .bold)
        subtitle.textAlignment = .center

        stack.addArrangedSubview(title)
        stack.addArrangedSubview(subtitle)

        for item in parameterInfo {

            let section = UIStackView()
            section.axis = .vertical
            section.spacing = 7

            let label = UILabel()
            label.text = item.1
            label.textColor = .white
            label.font = .boldSystemFont(ofSize: 13)

            let slider = UISlider()
            slider.minimumValue = item.2
            slider.maximumValue = item.3
            slider.value = item.2 == 0 ? 1 : item.2
            slider.tag = Int(item.0)
            slider.addTarget(
                self,
                action: #selector(sliderChanged(_:)),
                for: .valueChanged
            )

            controls[item.0] = slider

            section.addArrangedSubview(label)
            section.addArrangedSubview(slider)

            stack.addArrangedSubview(section)
        }

        scroll.addSubview(stack)
        view.addSubview(scroll)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor)
        ])
    }

    @objc private func sliderChanged(_ slider: UISlider) {

        guard let unit = audioUnit,
              let parameter = unit.parameterTree?.parameter(
                withAddress: AUParameterAddress(slider.tag)
              ) else {
            return
        }

        parameter.value = slider.value
    }

    func createAudioUnit(
        with componentDescription: AudioComponentDescription
    ) throws -> AUAudioUnit {

        let unit = try UCAudioUnit(
            componentDescription: componentDescription,
            options: []
        )

        audioUnit = unit
        return unit
    }
}
