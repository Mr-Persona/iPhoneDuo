import SnapKit
import UIKit

class CardView: UIView {
    private let content: [UIView]
    private let spacing: CGFloat
    private let inset: CGFloat
    lazy var body = vertical([], spacing: spacing)

    init(_ views: [UIView], spacing: CGFloat = 14, inset: CGFloat = 18) {
        content = views
        self.spacing = spacing
        self.inset = inset
        super.init(frame: .zero)
        setupUI()
        makeConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = Palette.card
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous
        content.forEach(body.addArrangedSubview)
        addSubview(body)
    }

    private func makeConstraints() {
        body.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(inset)
        }
    }
}
