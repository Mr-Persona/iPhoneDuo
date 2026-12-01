import SnapKit
import UIKit

final class SearchCommunityCell: UICollectionViewCell {
    private lazy var artView = UIView()
    private lazy var emojiLabel: UILabel = {
        let emojiLabel = label("")
        emojiLabel.font = .systemFont(ofSize: 54)
        return emojiLabel
    }()

    private lazy var nameLabel = label("", style: .headline)
    private lazy var introductionLabel = label("", style: .subheadline, color: .secondaryLabel)
    private lazy var memberLabel = label("", style: .caption1, color: Palette.accent)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        makeConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.backgroundColor = Palette.card
        contentView.layer.cornerRadius = 20
        contentView.clipsToBounds = true
        artView.addSubview(emojiLabel)
        contentView.addSubview(artView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(introductionLabel)
        contentView.addSubview(memberLabel)
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    private func makeConstraints() {
        artView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(120)
        }
        emojiLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
        nameLabel.snp.makeConstraints {
            $0.top.equalTo(artView.snp.bottom).offset(14)
            $0.leading.trailing.equalToSuperview().inset(14)
        }
        introductionLabel.snp.makeConstraints {
            $0.top.equalTo(nameLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalTo(nameLabel)
        }
        memberLabel.snp.makeConstraints {
            $0.top.equalTo(introductionLabel.snp.bottom).offset(12)
            $0.leading.trailing.equalTo(nameLabel)
            $0.bottom.lessThanOrEqualToSuperview().inset(14)
        }
    }

    func configure(_ community: Community) {
        emojiLabel.text = community.emoji
        nameLabel.text = community.name
        introductionLabel.text = community.subtitle
        memberLabel.text = "\(community.members) 位邻居"
        artView.backgroundColor = Palette.colors[community.id % Palette.colors.count].withAlphaComponent(0.14)
        makeConstraints(for: community)
        accessibilityLabel = "\(community.name)，\(community.subtitle)，\(community.members) 位邻居"
        accessibilityIdentifier = "search.community.\(community.id)"
    }

    private func makeConstraints(for community: Community) {
        artView.snp.updateConstraints {
            $0.height.equalTo(Self.artHeight(for: community))
        }
    }

    /// 测量字体、文本宽度和实际卡片一致，避免瀑布流文字被裁切。
    static func height(for community: Community, width: CGFloat) -> CGFloat {
        let textWidth = max(1, width - 28)
        return artHeight(for: community)
            + textHeight(community.name, style: .headline, width: textWidth)
            + textHeight(community.subtitle, style: .subheadline, width: textWidth)
            + textHeight("\(community.members) 位邻居", style: .caption1, width: textWidth)
            + 48
    }

    private static func artHeight(for community: Community) -> CGFloat {
        return 120 + CGFloat(community.id % 5) * 24
    }

    private static func textHeight(_ text: String, style: UIFont.TextStyle, width: CGFloat) -> CGFloat {
        let rect = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: UIFont.preferredFont(forTextStyle: style)],
            context: nil
        )
        return ceil(rect.height)
    }
}
