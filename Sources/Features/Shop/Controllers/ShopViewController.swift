import SnapKit
import UIKit

final class ShopViewController: ScrollPageController, UISearchBarDelegate {
    private let viewModel = ShopViewModel()
    private var columnCount = 2
    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "搜一搜，发现身边的好物"
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        searchBar.returnKeyType = .search
        searchBar.accessibilityIdentifier = "shop.search"
        return searchBar
    }()

    private lazy var welcomeLabel = label("好物就在家门口", style: .largeTitle, color: .systemOrange)
    private lazy var subtitleLabel = label("邻里好价 · 每天都有新发现", style: .subheadline, color: .secondaryLabel)
    private lazy var categoryButtons: [UIButton] = viewModel.categories.enumerated().map { index, category in
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.plain()
        configuration.title = category
        configuration.image = UIImage(systemName: viewModel.symbols[index])
        configuration.imagePlacement = .top
        configuration.imagePadding = 10
        configuration.baseForegroundColor = .systemOrange
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 2, bottom: 12, trailing: 2)
        button.configuration = configuration
        button.layer.cornerRadius = 16
        button.accessibilityIdentifier = "shop.category.\(category)"
        button.addAction(
            UIAction { [weak self] _ in
                self?.viewModel.selectCategory(category)
            },
            for: .touchUpInside
        )
        return button
    }

    private lazy var categoryRows: [UIStackView] = [horizontal([], spacing: 8), horizontal([], spacing: 8)]
    private lazy var categoriesView = vertical([], spacing: 8)
    private lazy var promotionView = ShopPromotionView()
    private lazy var benefitsLabel: UILabel = {
        let benefitsLabel = label("✓ 附近好店    ✓ 邻里精选    ✓ 好物好价", style: .caption1, color: .systemOrange)
        benefitsLabel.textAlignment = .center
        return benefitsLabel
    }()

    private lazy var resultTitleLabel = label("猜你喜欢", style: .title2)
    private lazy var productsStack = vertical([], spacing: 14)
    private lazy var emptyLabel = label("暂时没有找到好物，换个关键词试试吧", style: .subheadline, color: .secondaryLabel)
    private lazy var productCards: [ShopProductCard] = []

    override func setupUI() {
        super.setupUI()
        [
            welcomeLabel, subtitleLabel, searchBar, categoriesView, promotionView, benefitsLabel, resultTitleLabel,
            productsStack,
        ]
        .forEach(stack.addArrangedSubview)
        for (index, button) in categoryButtons.enumerated() {
            categoryRows[index / 4].addArrangedSubview(button)
        }
        categoryRows.forEach { row in
            row.distribution = .fillEqually
            categoriesView.addArrangedSubview(row)
        }
    }

    override func makeConstraints() {
        super.makeConstraints()
        promotionView.snp.makeConstraints {
            $0.height.greaterThanOrEqualTo(172)
        }
    }

    override func loadData() {
        super.loadData()
        title = "邻里购"
        viewModel.onChange = { [weak self] in self?.renderProducts() }
        viewModel.load()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let columns = view.bounds.width >= 760 ? 4 : 2
        // 仅在列数变化时重排，避免布局回调反复创建商品卡片。
        guard columns != columnCount else { return }
        columnCount = columns
        renderProducts()
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.search(searchText)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }

    /// 按 ViewModel 的输出刷新商品展示，列数由当前页面宽度决定。
    private func renderProducts() {
        let filtered = viewModel.products
        resultTitleLabel.text = viewModel.resultTitle
        for (index, button) in categoryButtons.enumerated() {
            let selected = viewModel.categories[index] == viewModel.selectedCategory
            button.backgroundColor = selected ? UIColor.systemOrange.withAlphaComponent(0.12) : .clear
            button.isSelected = selected
        }
        productsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        productCards = filtered.map { product in
            let card = ShopProductCard(product: product)
            card.addAction(
                UIAction { [weak self] _ in
                    self?.view.endEditing(true)
                    self?.navigationController?.pushViewController(
                        ShopProductDetailController(product: product),
                        animated: true
                    )
                },
                for: .touchUpInside
            )
            return card
        }
        guard !productCards.isEmpty else {
            productsStack.addArrangedSubview(emptyLabel)
            return
        }
        for start in stride(from: 0, to: productCards.count, by: columnCount) {
            let row = horizontal([], spacing: 12)
            row.alignment = .fill
            row.distribution = .fillEqually
            for index in start..<(start + columnCount) {
                if index < productCards.count {
                    row.addArrangedSubview(productCards[index])
                } else {
                    // 补齐末行，保持商品卡片宽度一致。
                    row.addArrangedSubview(UIView())
                }
            }
            productsStack.addArrangedSubview(row)
        }
    }
}
