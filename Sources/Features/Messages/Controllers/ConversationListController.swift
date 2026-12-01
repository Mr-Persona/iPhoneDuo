import SnapKit
import UIKit

final class ConversationListController: BaseViewController, UITableViewDataSource, UITableViewDelegate,
    UISearchBarDelegate
{
    var onSelect: ((Conversation) -> Void)?
    private let viewModel: ConversationListViewModel
    private lazy var eyebrowLabel = label("STAY CONNECTED", style: .caption1, color: Palette.accent)
    private lazy var titleLabel = label("最近聊天", style: .largeTitle)
    private lazy var hintLabel = label("每一个消息，都值得被回应", style: .subheadline, color: .secondaryLabel)
    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "搜索联系人"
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
        table.register(ConversationCell.self, forCellReuseIdentifier: "contact")
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 94
        table.keyboardDismissMode = .onDrag
        table.accessibilityIdentifier = "message.list"
        return table
    }()

    init(conversations: [Conversation]) {
        viewModel = ConversationListViewModel(conversations: conversations)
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

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.load()
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.search(searchText)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.filtered.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "contact", for: indexPath)
        (cell as? ConversationCell)?.configure(viewModel.filtered[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        view.endEditing(true)
        onSelect?(viewModel.filtered[indexPath.row])
    }
}
