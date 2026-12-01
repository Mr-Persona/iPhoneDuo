import SnapKit
import UIKit

final class CommunityCell: UITableViewCell {
    private lazy var avatarHost = UIView()
    private lazy var avatar = AvatarView(emoji: "", color: Palette.accent, size: 52)
    private lazy var nameLabel = label("", style: .headline)
    private lazy var subtitleLabel = label("", style: .caption1, color: .secondaryLabel)
    private lazy var metaLabel = label("", style: .caption2, color: .tertiaryLabel)
    private lazy var selectionBackground = UIView()
    private lazy var text = vertical([nameLabel, subtitleLabel, metaLabel], spacing: 6)
    private lazy var arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
    private lazy var row = horizontal([avatarHost, text, arrow], spacing: 14)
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
        selectionBackground.backgroundColor = Palette.accent.withAlphaComponent(0.08)
        selectionBackground.layer.cornerRadius = 18
        selectedBackgroundView = selectionBackground
        arrow.tintColor = .tertiaryLabel
        arrow.setContentHuggingPriority(.required, for: .horizontal)
        contentView.addSubview(row)
    }

    private func makeConstraints() {
        avatar.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        row.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 17, left: 20, bottom: 17, right: 20))
        }
        avatarHost.snp.makeConstraints {
            $0.size.equalTo(52)
        }
        arrow.snp.makeConstraints {
            $0.width.equalTo(8)
        }
    }

    func configure(_ community: Community) {
        avatar.configure(emoji: community.emoji, color: Palette.colors[community.id % Palette.colors.count])
        nameLabel.text = community.name
        subtitleLabel.text = community.subtitle
        metaLabel.text = "\(community.members) 位邻居 · 今日 \(community.id + 6) 条新鲜事"
        accessibilityLabel = community.name
        accessibilityIdentifier = "community.row.\(community.id)"
    }
}
