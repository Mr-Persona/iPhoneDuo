import SnapKit
import UIKit

final class NoteCardView: UIView {
    private let emoji: String
    private let noteTitle: String
    private let color: UIColor
    private let likes: Int
    private let author: String
    private lazy var art: UIView = {
        let art = UIView()
        art.layer.cornerRadius = 18
        return art
    }()

    private lazy var emojiLabel: UILabel = {
        let emojiLabel = label("")
        emojiLabel.font = .systemFont(ofSize: 64)
        return emojiLabel
    }()

    private lazy var titleLabel = label("", style: .headline)
    private lazy var authorLabel = label("", style: .caption2, color: .secondaryLabel)
    private lazy var body = vertical([], spacing: 10)

    init(emoji: String, title: String, color: UIColor, likes: Int, author: String) {
        self.emoji = emoji
        noteTitle = title
        self.color = color
        self.likes = likes
        self.author = author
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
        art.addSubview(emojiLabel)
        [art, titleLabel, authorLabel].forEach(body.addArrangedSubview)
        addSubview(body)
    }

    private func makeConstraints() {
        body.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(12)
        }
        emojiLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
        art.snp.makeConstraints {
            $0.height.equalTo(148)
        }
    }

    private func loadData() {
        art.backgroundColor = color.withAlphaComponent(0.16)
        emojiLabel.text = emoji
        titleLabel.text = noteTitle
        authorLabel.text = "\(author)  ♡ \(likes)"
    }
}
