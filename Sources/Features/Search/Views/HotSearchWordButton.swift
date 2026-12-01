import SnapKit
import UIKit

final class HotSearchWordButton: UIButton {
    init(word: String, color: UIColor) {
        super.init(frame: .zero)
        var config = UIButton.Configuration.tinted()
        config.title = word
        config.baseForegroundColor = color
        config.baseBackgroundColor = color.withAlphaComponent(0.12)
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 18, bottom: 10, trailing: 18)
        configuration = config
        titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        titleLabel?.adjustsFontForContentSizeCategory = true
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
        accessibilityLabel = word
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
