import SnapKit
import UIKit

final class CommunityListController: BaseViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate
{
    var onSelect: ((Community) -> Void)?
    private let viewModel: CommunityListViewModel
    private lazy var eyebrowLabel = label("NEIGHBORHOOD", style: .caption1, color: Palette.accent)
    private lazy var titleLabel = label("我的社区", style: .largeTitle)
    private lazy var hintLabel = label("在这里，遇见熟悉的温暖", style: .subheadline, color: .secondaryLabel)
    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "搜索社区"
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        return searchBar
    }()

    private lazy var header = vertical([], spacing: 9)
    private lazy var table: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.dataSource = self
        table.delegate = self
        table.register(CommunityCell.self, forCellReuseIdentifier: "community")
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 100
        table.keyboardDismissMode = .onDrag
        table.accessibilityIdentifier = "community.list"
        return table
    }()

    init(communities: [Community]) {
        viewModel = CommunityListViewModel(communities: communities)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupUI() {
        super.setupUI()
        view.backgroundColor = Palette.card
        [eyebrowLabel, titleLabel, hintLabel, searchBar].forEach(header.addArrangedSubview)
        view.addSubview(header)
        view.addSubview(table)
    }

    override func makeConstraints() {
        super.makeConstraints()
        header.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            $0.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
        }
        table.snp.makeConstraints {
            $0.top.equalTo(header.snp.bottom).offset(10)
            $0.leading.trailing.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }

    override func loadData() {
        super.loadData()
        viewModel.onChange = { [weak self] in self?.table.reloadData() }
        viewModel.load()
    }

    func searchBarShouldBeginEditing(_ searchBar: UISearchBar) -> Bool {
        let search = SearchViewController(communities: viewModel.communities)
        search.onSelectCommunity = { [weak self] community in
            self?.onSelect?(community)
        }
        let navigation = UINavigationController(rootViewController: search)
        navigation.modalPresentationStyle = .fullScreen
        present(navigation, animated: true)
        return false
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.search(searchText)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.filtered.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "community", for: indexPath)
        (cell as? CommunityCell)?.configure(viewModel.filtered[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        view.endEditing(true)
        onSelect?(viewModel.filtered[indexPath.row])
    }
}
