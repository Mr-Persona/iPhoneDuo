import SnapKit
import UIKit

final class ConversationCell: UITableViewCell {
    private lazy var avatarHost = UIView()
    private lazy var avatar = AvatarView(emoji: "", color: Palette.accent, size: 52)
    private lazy var nameLabel = label("", style: .headline)
    private lazy var preview = label("", style: .subheadline, color: .secondaryLabel)
    private lazy var time = label("", style: .caption2, color: .tertiaryLabel)
    private lazy var selectionBackground = UIView()
    private lazy var top = horizontal([nameLabel, UIView(), time])
    private lazy var row = horizontal([avatarHost, vertical([top, preview], spacing: 8)], spacing: 13)
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        makeConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        avatarHost.addSubview(avatar)
        backgroundColor = .clear
        preview.numberOfLines = 1
        selectionBackground.backgroundColor = Palette.accent.withAlphaComponent(0.08)
        selectionBackground.layer.cornerRadius = 18
        selectedBackgroundView = selectionBackground
        time.setContentHuggingPriority(.required, for: .horizontal)
        contentView.addSubview(row)
    }

    private func makeConstraints() {
        avatar.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        row.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 18, left: 20, bottom: 18, right: 20))
        }
        avatarHost.snp.makeConstraints {
            $0.size.equalTo(52)
        }
    }

    func configure(_ conversation: Conversation) {
        avatar.configure(emoji: conversation.person.emoji, color: Palette.colors[conversation.person.colorIndex])
        nameLabel.text = conversation.person.name
        preview.text = conversation.messages.last?.text
        time.text = conversation.messages.last?.time
        accessibilityLabel = conversation.person.name
        accessibilityIdentifier = "message.row.\(conversation.id)"
    }
}
