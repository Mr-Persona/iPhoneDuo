import SnapKit
import UIKit

final class PopupViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    var onSelectStyle: ((CommunityNavigationStyle) -> Void)?
    var onRunTabCollapseDemo: (() -> Void)?

    private let viewModel: NavigationSettingsViewModel
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(NavigationSettingsCell.self, forCellReuseIdentifier: "style")
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 92
        tableView.alwaysBounceVertical = true
        tableView.accessibilityIdentifier = "navigationSettings.list"
        return tableView
    }()

    private lazy var doneButton = UIBarButtonItem(
        title: "完成",
        style: .done,
        target: self,
        action: #selector(closePopup)
    )

    init(selectedStyle: CommunityNavigationStyle) {
        viewModel = NavigationSettingsViewModel(selectedStyle: selectedStyle)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupUI() {
        super.setupUI()
        navigationItem.rightBarButtonItem = doneButton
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
        title = "设置导航栏"
        viewModel.onChange = { [weak self] in self?.tableView.reloadData() }
        viewModel.onSelect = { [weak self] action in
            guard let self else { return }
            let onStyle = onSelectStyle
            let onDemo = onRunTabCollapseDemo
            dismiss(animated: true) {
                switch action {
                case .style(let style): onStyle?(style)
                case .collapseTabs: onDemo?()
                }
            }
        }
        viewModel.load()
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.count(in: section)
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return section == 0 ? "选择社区详情页的操作样式" : "TabBar Demo"
    }

    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        if section == 1 {
            return "仅收起 Tab 入口，当前页面不变；点击“我的”恢复 3+1 布局。"
        }
        return "选择后自动关闭弹窗，并更新社区详情页的导航栏。设置入口始终保留，可随时切换。"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "style", for: indexPath)
        (cell as? NavigationSettingsCell)?.configure(viewModel.option(at: indexPath))
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.select(at: indexPath)
    }

    @objc private func closePopup() {
        dismiss(animated: true)
    }
}

@available(iOS 27.1, *)
extension PopupViewController {
    /// 禁用弹窗的竖向栏，由系统调整栏布局。
    override var preferredVerticalBarBehavior: UIVerticalBarBehavior {
        return .disabled
    }
}
