import SnapKit
import UIKit

final class SearchViewController: BaseViewController, UISearchBarDelegate, UICollectionViewDataSource,
    UICollectionViewDelegate, SearchWaterfallLayoutDelegate
{
    var onSelectCommunity: ((Community) -> Void)?

    private let viewModel: SearchViewModel
    private var isPageVisible = false
    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "搜索社区、活动和邻里生活"
        searchBar.searchBarStyle = .minimal
        searchBar.returnKeyType = .search
        searchBar.delegate = self
        searchBar.accessibilityIdentifier = "search.input"
        return searchBar
    }()

    private lazy var waterfallLayout: SearchWaterfallLayout = {
        let layout = SearchWaterfallLayout()
        layout.delegate = self
        return layout
    }()

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: waterfallLayout)
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.keyboardDismissMode = .onDrag
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(SearchCommunityCell.self, forCellWithReuseIdentifier: "community")
        collectionView.register(
            SearchResultsHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: "header"
        )
        collectionView.accessibilityIdentifier = "search.results"
        return collectionView
    }()

    private lazy var closeButton = UIBarButtonItem(
        title: "关闭",
        style: .plain,
        target: self,
        action: #selector(closeSearch)
    )

    private lazy var scrollToTopButton = UIBarButtonItem(
        title: "回到顶部",
        image: UIImage(systemName: "arrow.up.to.line"),
        primaryAction: UIAction { [weak self] _ in
            self?.scrollToTop()
        }
    )

    private lazy var refreshWordsButton = UIBarButtonItem(
        title: "刷新热词",
        image: UIImage(systemName: "arrow.clockwise"),
        primaryAction: UIAction { [weak self] _ in
            self?.refreshHotWords()
        }
    )

    private lazy var clearSearchButton = UIBarButtonItem(
        title: "清空搜索",
        image: UIImage(systemName: "xmark.circle"),
        primaryAction: UIAction { [weak self] _ in
            self?.searchBar.text = ""
            self?.view.endEditing(true)
            self?.filterCommunities(with: "")
        }
    )

    init(communities: [Community]) {
        viewModel = SearchViewModel(communities: communities)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupUI() {
        super.setupUI()
        navigationItem.rightBarButtonItem = closeButton
        view.addSubview(searchBar)
        view.addSubview(collectionView)
        // 使用导航控制器的工具栏，按钮才能参与 Duo 的系统竖向栏布局。
        setToolbarItems(
            [
                UIBarButtonItem(systemItem: .flexibleSpace),
                scrollToTopButton,
                refreshWordsButton,
                clearSearchButton,
            ],
            animated: false
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateTextLayout),
            name: UIContentSizeCategory.didChangeNotification,
            object: nil
        )
    }

    override func makeConstraints() {
        super.makeConstraints()
        searchBar.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            $0.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(12)
        }
        collectionView.snp.makeConstraints {
            $0.top.equalTo(searchBar.snp.bottom).offset(8)
            $0.leading.trailing.equalTo(view.safeAreaLayoutGuide)
            $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top)
        }

    }

    override func loadData() {
        super.loadData()
        title = "社区搜索"
        viewModel.onChange = { [weak self] in
            guard let self else { return }
            clearSearchButton.isEnabled = !viewModel.keyword.isEmpty
            collectionView.reloadData()
            waterfallLayout.invalidateLayout()
            collectionView.setContentOffset(.zero, animated: false)
        }
        viewModel.onHotWordsChange = { [weak self] in
            guard let self else { return }
            visibleHeader?.configure(words: viewModel.hotWords, resultTitle: viewModel.resultTitle)
            scrollToTop()
        }
        viewModel.load()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.toolbar.tintColor = Palette.accent
        navigationController?.toolbar.accessibilityIdentifier = "search.toolbar"
        navigationController?.setToolbarHidden(false, animated: animated)
        isPageVisible = true
        visibleHeader?.setScrollingEnabled(true)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isPageVisible = false
        visibleHeader?.setScrollingEnabled(false)
    }

    private var visibleHeader: SearchResultsHeaderView? {
        return collectionView.supplementaryView(
            forElementKind: UICollectionView.elementKindSectionHeader,
            at: IndexPath(item: 0, section: 0)
        ) as? SearchResultsHeaderView
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filterCommunities(with: searchText)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }

    private func filterCommunities(with text: String) {
        viewModel.search(text)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.results.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell
    {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "community", for: indexPath)
        (cell as? SearchCommunityCell)?.configure(viewModel.results[indexPath.item])
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        let view = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: "header",
            for: indexPath
        )
        if let header = view as? SearchResultsHeaderView {
            header.configure(words: viewModel.hotWords, resultTitle: viewModel.resultTitle)
            header.onSelectWord = { [weak self] word in
                self?.searchBar.text = word
                self?.filterCommunities(with: word)
            }
            header.setScrollingEnabled(isPageVisible)
        }
        return view
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        view.endEditing(true)
        let community = viewModel.results[indexPath.item]
        let onSelectCommunity = onSelectCommunity
        // 由社区首页统一路由，搜索页不处理单双列导航。
        dismiss(animated: true) {
            onSelectCommunity?(community)
        }
    }

    func waterfallLayout(
        _ layout: SearchWaterfallLayout,
        heightForItemAt indexPath: IndexPath,
        width: CGFloat
    ) -> CGFloat {
        return SearchCommunityCell.height(for: viewModel.results[indexPath.item], width: width)
    }

    func headerHeight(for layout: SearchWaterfallLayout, width: CGFloat) -> CGFloat {
        return SearchResultsHeaderView.height(for: width, resultTitle: viewModel.resultTitle)
    }

    // 动态字号变化后，卡片和头部都需重新计算高度。
    @objc private func updateTextLayout() {
        collectionView.reloadData()
        waterfallLayout.invalidateLayout()
    }

    private func scrollToTop() {
        view.endEditing(true)
        collectionView.setContentOffset(
            CGPoint(x: 0, y: -collectionView.adjustedContentInset.top),
            animated: true
        )
    }

    private func refreshHotWords() {
        viewModel.refreshHotWords()
    }

    @objc private func closeSearch() {
        dismiss(animated: true)
    }
}
