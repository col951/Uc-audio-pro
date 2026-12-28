
import UIKit
import AudioToolbox
import CoreAudioKit

final class AudioUnitViewController: AUViewController, AUAudioUnitFactory {

    private var audioUnit: UCAudioUnit?

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black

        let titleLabel = UILabel()
        titleLabel.text = "UC AUDIO PRO"
        titleLabel.textColor = .white
        titleLabel.font = .boldSystemFont(ofSize: 28)
        titleLabel.textAlignment = .center

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Professional Audio Processing"
        subtitleLabel.textColor = .lightGray
        subtitleLabel.textAlignment = .center

        let stack = UIStackView(
            arrangedSubviews: [titleLabel, subtitleLabel]
        )

        stack.axis = .vertical
        stack.spacing = 15
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            stack.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            )
        ])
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
