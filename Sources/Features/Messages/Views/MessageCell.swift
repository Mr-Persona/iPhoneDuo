import SnapKit
import UIKit

final class MessageCell: UITableViewCell {
    private lazy var bubble = UIView()
    private lazy var messageLabel = label("")
    private lazy var avatarHost = UIView()
    private lazy var avatar = AvatarView(emoji: "", color: Palette.accent, size: 36)
    private lazy var caption = label("", style: .caption2, color: .secondaryLabel)
    private lazy var nameLabel = label("", style: .caption1, color: .secondaryLabel)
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
        selectionStyle = .none
        bubble.layer.cornerRadius = 18
        bubble.layer.cornerCurve = .continuous
        [bubble, avatarHost, caption, nameLabel].forEach(contentView.addSubview)
        bubble.addSubview(messageLabel)
    }

    private func makeConstraints() {
        avatar.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        messageLabel.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(14)
        }
        avatarHost.snp.makeConstraints {
            $0.size.equalTo(36)
            $0.top.equalToSuperview().offset(14)
        }
        nameLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(12)
        }
        bubble.snp.makeConstraints {
            $0.top.equalTo(nameLabel.snp.bottom).offset(5)
            $0.width.lessThanOrEqualTo(contentView).multipliedBy(0.72)
        }
        caption.snp.makeConstraints {
            $0.top.equalTo(bubble.snp.bottom).offset(5)
            $0.bottom.equalToSuperview().inset(10)
        }
    }

    func configure(_ message: ChatMessage, person: Resident) {
        avatar.configure(emoji: message.outgoing ? "🧑🏻‍🎨" : person.emoji, color: Palette.colors[person.colorIndex])
        nameLabel.text = message.outgoing ? "我" : person.name
        messageLabel.text = message.text
        messageLabel.textColor = message.outgoing ? .white : .label
        caption.text = message.time
        bubble.backgroundColor = message.outgoing ? Palette.accent : Palette.card
        makeConstraints(outgoing: message.outgoing)
    }

    private func makeConstraints(outgoing: Bool) {
        avatarHost.snp.remakeConstraints {
            $0.size.equalTo(36)
            $0.top.equalToSuperview().offset(14)
            if outgoing { $0.trailing.equalToSuperview().inset(14) } else { $0.leading.equalToSuperview().inset(14) }
        }
        nameLabel.snp.remakeConstraints {
            $0.top.equalToSuperview().offset(12)
            if outgoing {
                $0.trailing.equalTo(avatarHost.snp.leading).offset(-10)
            } else {
                $0.leading.equalTo(avatarHost.snp.trailing).offset(10)
            }
        }
        bubble.snp.remakeConstraints {
            $0.top.equalTo(nameLabel.snp.bottom).offset(5)
            $0.width.lessThanOrEqualTo(contentView).multipliedBy(0.72)
            if outgoing { $0.trailing.equalTo(nameLabel) } else { $0.leading.equalTo(nameLabel) }
        }
        caption.snp.remakeConstraints {
            $0.top.equalTo(bubble.snp.bottom).offset(5)
            $0.bottom.equalToSuperview().inset(10)
            if outgoing { $0.trailing.equalTo(bubble) } else { $0.leading.equalTo(bubble) }
        }
    }
}
