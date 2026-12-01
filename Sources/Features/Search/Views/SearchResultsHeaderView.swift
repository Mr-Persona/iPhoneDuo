import SnapKit
import UIKit

final class SearchResultsHeaderView: UICollectionReusableView {
    var onSelectWord: ((String) -> Void)?

    private var words: [String] = []
    private lazy var titleLabel = label("热门搜索", style: .title2)
    private lazy var subtitleLabel = label("看看邻居们都在关注什么，点击热词立即搜索", style: .subheadline, color: .secondaryLabel)
    private lazy var resultTitleLabel = label("", style: .headline)
    private lazy var marqueeView: HotSearchMarqueeView = {
        let marqueeView = HotSearchMarqueeView()
        marqueeView.onSelectWord = { [weak self] word in
            self?.onSelectWord?(word)
        }
        return marqueeView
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
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        addSubview(marqueeView)
        addSubview(resultTitleLabel)
    }

    private func makeConstraints() {
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(20)
            $0.leading.trailing.equalToSuperview().inset(24)
        }
        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalTo(titleLabel)
        }
        marqueeView.snp.makeConstraints {
            $0.top.equalTo(subtitleLabel.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(204)
        }
        resultTitleLabel.snp.makeConstraints {
            $0.top.equalTo(marqueeView.snp.bottom).offset(20)
            $0.leading.trailing.equalTo(titleLabel)
            $0.bottom.lessThanOrEqualToSuperview().inset(16)
        }
    }

    func configure(words: [String], resultTitle: String) {
        // 只更新结果标题时保留热词滚动位置。
        if self.words != words {
            self.words = words
            marqueeView.configure(words: words)
        }
        resultTitleLabel.text = resultTitle
    }

    func setScrollingEnabled(_ enabled: Bool) {
        marqueeView.setScrollingEnabled(enabled)
    }

    static func height(for width: CGFloat, resultTitle: String) -> CGFloat {
        let entries: [(String, UIFont.TextStyle)] = [
            ("热门搜索", .title2),
            ("看看邻居们都在关注什么，点击热词立即搜索", .subheadline),
            (resultTitle, .headline),
        ]
        let textHeight = entries.reduce(CGFloat.zero) { height, entry in
            let rect = (entry.0 as NSString).boundingRect(
                with: CGSize(width: max(1, width - 48), height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: [.font: UIFont.preferredFont(forTextStyle: entry.1)],
                context: nil
            )
            return height + ceil(rect.height)
        }
        return textHeight + 284
    }
}
