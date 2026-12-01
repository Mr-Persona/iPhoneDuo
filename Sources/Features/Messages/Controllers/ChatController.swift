import SnapKit
import UIKit

final class ChatController: BaseViewController, UITableViewDataSource, UITextFieldDelegate {
    private let viewModel: ChatViewModel
    private lazy var status: UILabel = {
        let status = label("", style: .caption1, color: .secondaryLabel)
        status.textAlignment = .center
        return status
    }()

    private lazy var table: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 90
        table.keyboardDismissMode = .interactive
        table.dataSource = self
        table.register(MessageCell.self, forCellReuseIdentifier: "bubble")
        table.accessibilityIdentifier = "chat.messages"
        return table
    }()

    private lazy var input: UITextField = {
        let input = UITextField()
        input.placeholder = "分享此刻，聊聊日常…"
        input.backgroundColor = Palette.background
        input.layer.cornerRadius = 18
        input.font = .preferredFont(forTextStyle: .body)
        input.adjustsFontForContentSizeCategory = true
        input.leftView = inputPadding
        input.leftViewMode = .always
        input.returnKeyType = .send
        input.delegate = self
        input.accessibilityIdentifier = "chat.input"
        input.addTarget(self, action: #selector(inputChanged), for: .editingChanged)
        return input
    }()

    private lazy var send: UIButton = {
        let send = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: "arrow.up")
        config.baseBackgroundColor = Palette.accent
        config.cornerStyle = .capsule
        send.configuration = config
        send.accessibilityLabel = "发送"
        send.accessibilityIdentifier = "chat.send"
        send.addAction(UIAction { [weak self] _ in self?.sendMessage() }, for: .touchUpInside)
        return send
    }()

    private lazy var composer: UIView = {
        let composer = UIView()
        composer.backgroundColor = Palette.card
        return composer
    }()

    private lazy var inputPadding = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
    init(conversation: Conversation) {
        viewModel = ChatViewModel(conversation: conversation)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setupUI() {
        super.setupUI()
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "更多",
            image: UIImage(systemName: "ellipsis"),
            menu: UIMenu(children: [
                UIAction(title: "消息免打扰", image: UIImage(systemName: "bell.slash")) { [weak self] action in
                    let alert = UIAlertController(title: "已开启消息免打扰", message: nil, preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "完成", style: .default))
                    self?.present(alert, animated: true)
                }
            ])
        )
        view.addSubview(status)
        view.addSubview(table)
        view.addSubview(composer)
        composer.addSubview(input)
        composer.addSubview(send)
    }

    override func makeConstraints() {
        super.makeConstraints()
        status.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            $0.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(12)
        }
        composer.snp.makeConstraints {
            $0.leading.trailing.equalTo(view.safeAreaLayoutGuide)
            // 输入栏跟随系统键盘，无需手动监听键盘高度。
            $0.bottom.equalTo(view.keyboardLayoutGuide.snp.top)
        }
        table.snp.makeConstraints {
            $0.top.equalTo(status.snp.bottom).offset(12)
            $0.leading.trailing.equalTo(view.safeAreaLayoutGuide)
            $0.bottom.equalTo(composer.snp.top)
        }
        input.snp.makeConstraints {
            $0.leading.top.bottom.equalToSuperview().inset(12)
            $0.height.greaterThanOrEqualTo(46)
            $0.trailing.equalTo(send.snp.leading).offset(-10)
        }
        send.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.centerY.equalTo(input)
            $0.size.equalTo(46)
        }
    }

    override func loadData() {
        super.loadData()
        title = viewModel.person.name
        status.text = viewModel.status
        viewModel.onDraftChange = { [weak self] in
            guard let self else { return }
            if input.text != viewModel.draft { input.text = viewModel.draft }
            send.isEnabled = viewModel.canSend
        }
        viewModel.onMessagesChange = { [weak self] in
            self?.table.reloadData()
            self?.scrollToBottom()
        }
        viewModel.load()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scrollToBottom()
    }
    @objc private func inputChanged() {
        viewModel.updateDraft(input.text ?? "")
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendMessage()
        return false
    }

    private func sendMessage() {
        viewModel.send()
    }

    private func scrollToBottom() {
        guard !viewModel.messages.isEmpty else { return }
        table.scrollToRow(at: IndexPath(row: viewModel.messages.count - 1, section: 0), at: .bottom, animated: false)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "bubble", for: indexPath)
        (cell as? MessageCell)?.configure(viewModel.messages[indexPath.row], person: viewModel.person)
        return cell
    }
}
