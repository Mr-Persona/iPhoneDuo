import SnapKit
import UIKit

/// 各行按不同速度循环滚动；使用真实 contentOffset，保持移动中热词的点击位置准确。
final class HotSearchMarqueeView: UIView {
    var onSelectWord: ((String) -> Void)?

    private var displayLink: CADisplayLink?
    private var previousTimestamp: CFTimeInterval = 0
    private var scrollingEnabled = true
    private lazy var ticker = MarqueeTicker(owner: self)
    private lazy var lanes: [HotSearchLane] = (0..<4).map { index in
        let lane = HotSearchLane(speed: CGFloat(22 + index * 5), color: Palette.colors[index])
        lane.onSelectWord = { [weak self] word in
            self?.onSelectWord?(word)
        }
        return lane
    }
    private lazy var stack: UIStackView = {
        let stack = vertical([], spacing: 12)
        stack.distribution = .fillEqually
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        makeConstraints()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateAnimationState),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateAnimationState),
            name: UIAccessibility.voiceOverStatusDidChangeNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateAnimationState),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(stopAnimation),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        displayLink?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        clipsToBounds = true
        lanes.forEach(stack.addArrangedSubview)
        addSubview(stack)
    }

    private func makeConstraints() {
        stack.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    func configure(words: [String]) {
        for (index, lane) in lanes.enumerated() {
            let offset = words.isEmpty ? 0 : index * 3 % words.count
            let rotated = Array(words.dropFirst(offset)) + Array(words.prefix(offset))
            lane.configure(words: rotated)
        }
        updateAnimationState()
    }

    func setScrollingEnabled(_ enabled: Bool) {
        scrollingEnabled = enabled
        updateAnimationState()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        updateAnimationState()
    }

    // 仅在前台且页面可见时播放；辅助功能开启时保留手动浏览。
    @objc private func updateAnimationState() {
        guard window != nil,
            scrollingEnabled,
            UIApplication.shared.applicationState == .active,
            !UIAccessibility.isReduceMotionEnabled,
            !UIAccessibility.isVoiceOverRunning
        else {
            stopAnimation()
            return
        }
        guard displayLink == nil else { return }
        let link = CADisplayLink(target: ticker, selector: #selector(MarqueeTicker.tick(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 30, preferred: 30)
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func stopAnimation() {
        displayLink?.invalidate()
        displayLink = nil
        previousTimestamp = 0
    }

    func advance(_ link: CADisplayLink) {
        guard previousTimestamp > 0 else {
            previousTimestamp = link.timestamp
            return
        }
        // 限制单帧位移，避免主线程卡顿后热词突然跳动。
        let elapsed = min(link.timestamp - previousTimestamp, 1.0 / 15.0)
        previousTimestamp = link.timestamp
        lanes.forEach { $0.advance(elapsed: elapsed) }
    }
}
