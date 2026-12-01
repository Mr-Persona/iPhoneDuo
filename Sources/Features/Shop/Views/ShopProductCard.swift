import SnapKit
import UIKit

final class ShopProductCard: UIControl {
    private let product: ShopProduct
    private lazy var artView = UIView()
    private lazy var emojiLabel: UILabel = {
        let emojiLabel = label("")
        emojiLabel.font = .systemFont(ofSize: 66)
        emojiLabel.textAlignment = .center
        return emojiLabel
    }()

    private lazy var badgeLabel = label("", style: .caption2, color: .systemOrange)
    private lazy var nameLabel: UILabel = {
        let nameLabel = label("", style: .headline)
        nameLabel.numberOfLines = 2
        return nameLabel
    }()

    private lazy var introductionLabel: UILabel = {
        let introductionLabel = label("", style: .caption1, color: .secondaryLabel)
        introductionLabel.numberOfLines = 2
        return introductionLabel
    }()

    private lazy var priceLabel = label("", style: .title2, color: .systemOrange)
    private lazy var body = vertical([], spacing: 8)
    private lazy var textStack = vertical([], spacing: 8)

    init(product: ShopProduct) {
        self.product = product
        super.init(frame: .zero)
        setupUI()
        makeConstraints()
        loadData()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = Palette.card
        layer.cornerRadius = 20
        clipsToBounds = true
        // 点击统一由外层 UIControl 接收，内部视图不拦截。
        body.isUserInteractionEnabled = false
        artView.addSubview(emojiLabel)
        artView.addSubview(badgeLabel)
        [nameLabel, introductionLabel, priceLabel].forEach(textStack.addArrangedSubview)
        body.addArrangedSubview(artView)
        body.addArrangedSubview(textStack)
        addSubview(body)
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    private func makeConstraints() {
        body.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        artView.snp.makeConstraints {
            $0.height.equalTo(156)
        }
        emojiLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
        badgeLabel.snp.makeConstraints {
            $0.top.leading.equalToSuperview().inset(12)
            $0.trailing.lessThanOrEqualToSuperview().inset(12)
        }
        textStack.isLayoutMarginsRelativeArrangement = true
        textStack.layoutMargins = UIEdgeInsets(top: 4, left: 12, bottom: 14, right: 12)
    }

    private func loadData() {
        emojiLabel.text = product.emoji
        nameLabel.text = product.name
        introductionLabel.text = product.introduction
        priceLabel.text = "¥\(product.price)"
        badgeLabel.text = product.badge
        artView.backgroundColor = product.color.withAlphaComponent(0.13)
        accessibilityLabel = "\(product.name)，\(product.price)元，\(product.badge)"
    }
}
