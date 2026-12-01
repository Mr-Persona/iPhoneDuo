import SnapKit
import UIKit

final class ShopProductDetailController: ScrollPageController {
    private let viewModel: ShopProductDetailViewModel
    private lazy var productCard = ShopProductCard(product: viewModel.product)
    private lazy var serviceLabel = label("社区精选好物，附近门店配送。商品与价格为本地演示数据。", style: .subheadline, color: .secondaryLabel)
    private lazy var cartButton: UIButton = {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.filled()
        configuration.title = "加入购物袋"
        configuration.image = UIImage(systemName: "bag.badge.plus")
        configuration.imagePadding = 8
        configuration.baseBackgroundColor = .systemOrange
        configuration.cornerStyle = .capsule
        button.configuration = configuration
        button.addAction(
            UIAction { [weak self] _ in
                self?.viewModel.addToCart()
            },
            for: .touchUpInside
        )
        return button
    }()

    init(product: ShopProduct) {
        viewModel = ShopProductDetailViewModel(product: product)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupUI() {
        super.setupUI()
        productCard.isUserInteractionEnabled = false
        [productCard, serviceLabel, cartButton].forEach(stack.addArrangedSubview)
    }

    override func makeConstraints() {
        super.makeConstraints()
        cartButton.snp.makeConstraints {
            $0.height.greaterThanOrEqualTo(50)
        }
    }

    override func loadData() {
        super.loadData()
        title = viewModel.product.name
        viewModel.onChange = { [weak self] in
            guard let self else { return }
            cartButton.configuration?.title = viewModel.cartTitle
            cartButton.isEnabled = !viewModel.addedToCart
        }
        viewModel.load()
    }
}
