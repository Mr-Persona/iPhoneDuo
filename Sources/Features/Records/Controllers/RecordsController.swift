import SnapKit
import UIKit

final class RecordsController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    private let viewModel: RecordsViewModel
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(RecordCell.self, forCellReuseIdentifier: "record")
        return tableView
    }()

    init(title: String, items: [String]) {
        viewModel = RecordsViewModel(title: title, items: items)
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupUI() {
        super.setupUI()
        view.addSubview(tableView)
    }

    override func makeConstraints() {
        super.makeConstraints()
        tableView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }

    override func loadData() {
        super.loadData()
        viewModel.onChange = { [weak self] in self?.tableView.reloadData() }
        viewModel.load()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "record", for: indexPath)
        (cell as? RecordCell)?.configure(
            title: viewModel.items[indexPath.row],
            subtitle: viewModel.subtitle,
            symbol: viewModel.symbol
        )
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let alert = UIAlertController(
            title: viewModel.items[indexPath.row],
            message: "这是本地演示内容，所有资料均为虚构。",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "完成", style: .default))
        present(alert, animated: true)
    }
}
