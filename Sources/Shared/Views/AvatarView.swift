import SnapKit
import UIKit

final class AvatarView: UIView {
    private let size: CGFloat
    private lazy var emojiLabel: UILabel = {
        let emojiLabel = label("")
        emojiLabel.font = .systemFont(ofSize: size * 0.50)
        emojiLabel.textAlignment = .center
        return emojiLabel
    }()

    init(emoji: String, color: UIColor, size: CGFloat = 48) {
        self.size = size
        super.init(frame: .zero)
        setupUI()
        makeConstraints()
        configure(emoji: emoji, color: color)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        layer.cornerRadius = size * 0.34
        isAccessibilityElement = false
        addSubview(emojiLabel)
    }

    private func makeConstraints() {
        snp.makeConstraints { $0.size.equalTo(size) }
        emojiLabel.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    func configure(emoji: String, color: UIColor) {
        emojiLabel.text = emoji
        backgroundColor = color.withAlphaComponent(0.13)
    }
}
