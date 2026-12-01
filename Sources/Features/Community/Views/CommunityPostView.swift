import SnapKit
import UIKit

/// 留言卡片在创建时绑定一条数据，点赞状态由 ViewModel 持有。
final class CommunityPostView: UIView {
    private let viewModel: CommunityPostViewModel
    private var post: CommunityPost { viewModel.post }
    private lazy var avatar = AvatarView(emoji: "", color: Palette.accent, size: 42)
    private lazy var nameLabel = label("", style: .headline)
    private lazy var timeLabel = label("", style: .caption1, color: .secondaryLabel)
    private lazy var messageLabel = label("")
    private lazy var info = vertical([], spacing: 3)
    private lazy var spacer = UIView()
    private lazy var row = horizontal([])
    private lazy var body = vertical([], spacing: 14)
    private lazy var likeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setContentHuggingPriority(.required, for: .horizontal)
        button.addAction(
            UIAction { [weak self] _ in
                self?.viewModel.toggleLike()
            },
            for: .touchUpInside
        )
        return button
    }()

    init(viewModel: CommunityPostViewModel) {
        self.viewModel = viewModel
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
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous
        [nameLabel, timeLabel].forEach(info.addArrangedSubview)
        [avatar, info, spacer, likeButton].forEach(row.addArrangedSubview)
        [row, messageLabel].forEach(body.addArrangedSubview)
        addSubview(body)
    }

    private func makeConstraints() {
        body.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(18)
        }
    }

    private func loadData() {
        avatar.configure(emoji: post.resident.emoji, color: Palette.colors[post.resident.colorIndex])
        nameLabel.text = post.resident.name
        timeLabel.text = post.time
        messageLabel.text = post.text
        viewModel.onChange = { [weak self] in self?.updateLikeButton() }
        updateLikeButton()
    }

    private func updateLikeButton() {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: viewModel.liked ? "heart.fill" : "heart")
        config.title = " \(viewModel.likes)"
        config.baseForegroundColor = viewModel.liked ? .systemPink : .secondaryLabel
        likeButton.configuration = config
    }
}
