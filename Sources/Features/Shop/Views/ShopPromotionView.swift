import SnapKit
import UIKit

final class ShopPromotionView: UIView {
    private lazy var titleLabel = label("邻里焕新季", style: .title1, color: .white)
    private lazy var subtitleLabel = label("家门口的好物，一起买更划算", style: .subheadline, color: .white)
    private lazy var badgeLabel = label("好物低至 9.9 元起", style: .headline, color: .white)
    private lazy var emojiLabel: UILabel = {
        let emojiLabel = label("🛍️")
        emojiLabel.font = .systemFont(ofSize: 72)
        return emojiLabel
    }()

    private lazy var gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [UIColor.systemOrange.cgColor, UIColor.systemRed.withAlphaComponent(0.85).cgColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        return gradient
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        makeConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        layer.cornerRadius = 24
        clipsToBounds = true
        layer.insertSublayer(gradientLayer, at: 0)
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        addSubview(badgeLabel)
        addSubview(emojiLabel)
    }

    private func makeConstraints() {
        titleLabel.snp.makeConstraints {
            $0.top.leading.equalToSuperview().inset(22)
            $0.trailing.lessThanOrEqualTo(emojiLabel.snp.leading).offset(-12)
        }
        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalTo(titleLabel)
        }
        badgeLabel.snp.makeConstraints {
            $0.top.equalTo(subtitleLabel.snp.bottom).offset(18)
            $0.leading.equalTo(titleLabel)
            $0.trailing.lessThanOrEqualTo(emojiLabel.snp.leading).offset(-12)
            $0.bottom.lessThanOrEqualToSuperview().inset(22)
        }
        emojiLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(18)
            $0.centerY.equalToSuperview()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        // 尺寸调整时同步渐变背景，关闭图层隐式动画。
        CATransaction.setDisableActions(true)
        gradientLayer.frame = bounds
        CATransaction.commit()
    }
}
