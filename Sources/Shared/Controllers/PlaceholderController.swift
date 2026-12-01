import SnapKit
import UIKit

final class PlaceholderController: BaseViewController {
    typealias Kind = PlaceholderKind
    private let viewModel: PlaceholderViewModel
    private lazy var image = IllustrationView(
        symbol: viewModel.symbol
    )
    private lazy var titleLabel: UILabel = {
        let titleLabel = label("", style: .title2)
        titleLabel.textAlignment = .center
        return titleLabel
    }()

    private lazy var subtitleLabel: UILabel = {
        let subtitleLabel = label("", style: .subheadline, color: .secondaryLabel)
        subtitleLabel.textAlignment = .center
        return subtitleLabel
    }()

    private lazy var stack: UIStackView = {
        let stack = vertical([], spacing: 20)
        stack.alignment = .center
        return stack
    }()

    init(kind: Kind) {
        viewModel = PlaceholderViewModel(kind: kind)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupUI() {
        super.setupUI()
        [image, titleLabel, subtitleLabel].forEach(stack.addArrangedSubview)
        view.addSubview(stack)
    }

    override func makeConstraints() {
        super.makeConstraints()
        image.snp.makeConstraints {
            $0.size.equalTo(180)
        }
        stack.snp.makeConstraints {
            $0.center.equalTo(view.safeAreaLayoutGuide)
            $0.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(28)
            $0.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-28)
        }
    }

    override func loadData() {
        super.loadData()
        viewModel.onChange = { [weak self] in
            guard let self else { return }
            titleLabel.text = viewModel.title
            subtitleLabel.text = viewModel.subtitle
            subtitleLabel.accessibilityIdentifier = viewModel.identifier
        }
        viewModel.load()
    }
}
