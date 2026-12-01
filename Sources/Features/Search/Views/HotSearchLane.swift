import SnapKit
import UIKit

final class HotSearchLane: UIScrollView {
    var onSelectWord: ((String) -> Void)?

    private let speed: CGFloat
    private let color: UIColor
    private lazy var firstGroup = horizontal([], spacing: 12)
    private lazy var secondGroup = horizontal([], spacing: 12)
    private lazy var contentStack = horizontal([], spacing: 12)

    init(speed: CGFloat, color: UIColor) {
        self.speed = speed
        self.color = color
        super.init(frame: .zero)
        setupUI()
        makeConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        isDirectionalLockEnabled = true
        secondGroup.accessibilityElementsHidden = true
        contentStack.addArrangedSubview(firstGroup)
        contentStack.addArrangedSubview(secondGroup)
        addSubview(contentStack)
    }

    private func makeConstraints() {
        contentStack.snp.makeConstraints {
            $0.edges.equalTo(contentLayoutGuide)
            $0.height.equalTo(frameLayoutGuide)
        }
    }

    func configure(words: [String]) {
        // 复制同一组热词，位移超过一组宽度后可无缝回绕。
        for group in [firstGroup, secondGroup] {
            group.arrangedSubviews.forEach { $0.removeFromSuperview() }
            for word in words {
                let button = HotSearchWordButton(word: word, color: color)
                button.addAction(
                    UIAction { [weak self] _ in
                        self?.onSelectWord?(word)
                    },
                    for: .touchUpInside
                )
                group.addArrangedSubview(button)
            }
        }
        contentOffset = .zero
    }

    func advance(elapsed: CFTimeInterval) {
        let cycleWidth = firstGroup.bounds.width + contentStack.spacing
        // 用户触摸或惯性滑动时暂停自动推进。
        guard !isTracking, !isDragging, !isDecelerating, cycleWidth > bounds.width else { return }
        let offset = max(0, contentOffset.x) + speed * CGFloat(elapsed)
        contentOffset.x = offset.truncatingRemainder(dividingBy: cycleWidth)
    }
}
