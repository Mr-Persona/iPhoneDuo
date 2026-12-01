import SnapKit
import UIKit

final class MainTabController: UITabBarController {
    // 根 ViewModel 持有共享仓库，各 Tab 的业务状态保持独立。
    private let viewModel = MainTabViewModel()
    private lazy var communities = CommunityListController(communities: viewModel.store.communities)
    private lazy var contacts = ConversationListController(conversations: viewModel.store.conversations)
    private lazy var communityHost = AdaptiveArrangementController(
        primary: communities,
        title: "社区",
        placeholder: .community
    )
    private lazy var messageHost = AdaptiveArrangementController(primary: contacts, title: "消息", placeholder: .message)
    private lazy var shop = ShopViewController()
    private lazy var profile = ProfileController()

    // 每个 Tab 独立持有导航栈，切换 Tab 时保留原页面。
    private lazy var navigationControllers: [DemoNavigationController] = {
        let roots: [(UIViewController, String, String, String)] = [
            (communityHost, "社区", "square.grid.2x2", "square.grid.2x2.fill"),
            (messageHost, "消息", "bubble.left.and.bubble.right", "bubble.left.and.bubble.right.fill"),
            (shop, "邻里购", "bag", "bag.fill"),
            (profile, "我的", "person.crop.circle", "person.crop.circle.fill"),
        ]
        return roots.map { root, title, icon, selected in
            let navigation = DemoNavigationController(rootViewController: root)
            navigation.tabBarItem = UITabBarItem(
                title: title,
                image: UIImage(systemName: icon),
                selectedImage: UIImage(systemName: selected)
            )
            return navigation
        }
    }()

    private var areTabsCollapsed = false
    private lazy var appTabs: [UITab] = {
        let identifiers = ["community", "messages", "shop", "profile"]
        return navigationControllers.enumerated().map { index, navigation in
            let item = navigation.tabBarItem
            let tab = UITab(
                title: item?.title ?? "",
                image: item?.image,
                identifier: identifiers[index]
            ) { _ in
                return navigation
            }
            tab.selectedImage = item?.selectedImage
            if tab.identifier == "profile" {
                tab.preferredPlacement = .pinned
            }
            return tab
        }
    }()

    private lazy var collapsedProfileButton: UIButton = {
        let button = UIButton(type: .system)
        var configuration = UIButton.Configuration.glass()
        configuration.title = "我的"
        configuration.image = UIImage(systemName: "person.crop.circle")
        configuration.imagePlacement = .top
        configuration.imagePadding = 4
        configuration.baseForegroundColor = Palette.accent
        configuration.cornerStyle = .capsule
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
        button.configuration = configuration
        button.isHidden = true
        button.accessibilityHint = "展开全部 Tab"
        button.accessibilityIdentifier = "tabs.expand"
        button.addAction(
            UIAction { [weak self] _ in
                self?.expandTabs()
            },
            for: .touchUpInside
        )
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        makeConstraints()
        loadData()
    }

    private func setupUI() {
        let store = viewModel.store
        communities.onSelect = { [weak communityHost] community in
            communityHost?.showDetail(CommunityDetailController(community: community, store: store))
        }
        contacts.onSelect = { [weak messageHost] conversation in
            messageHost?.showDetail(ChatController(conversation: conversation))
        }
        setTabs(appTabs, animated: false)
        // 系统将“我的”单独突出显示，形成三个常规入口 + 一个独立入口。
        prominentTabIdentifier = "profile"
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        view.addSubview(collapsedProfileButton)
    }

    /// 收起入口，不修改 tabs 和 selectedTab，保持当前页面及导航路径。
    func collapseTabBar() {
        guard !areTabsCollapsed else { return }
        areTabsCollapsed = true
        // 移除当前选中的 Tab 会触发页面切换，因此仅隐藏系统栏并显示展开按钮。
        setTabBarHidden(true, animated: false)
        collapsedProfileButton.isHidden = false
        view.bringSubviewToFront(collapsedProfileButton)
    }

    private func expandTabs() {
        guard areTabsCollapsed else { return }
        areTabsCollapsed = false
        collapsedProfileButton.isHidden = true
        setTabBarHidden(false, animated: false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if areTabsCollapsed {
            view.bringSubviewToFront(collapsedProfileButton)
        }
    }

    private func makeConstraints() {
        collapsedProfileButton.snp.makeConstraints {
            // 右侧安全区包含系统竖向栏，展开入口应贴近窗口边缘，而非内容区边缘。
            $0.trailing.equalToSuperview().inset(16)
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            $0.width.greaterThanOrEqualTo(72)
            $0.height.greaterThanOrEqualTo(64)
        }
    }

    private func loadData() {
        #if DEBUG
        // 显式启动参数仅用于截图检查；正常启动时右列保持占位页。
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "--preview"), arguments.indices.contains(index + 1) {
            let preview = arguments[index + 1]
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                [weak self, weak communityHost, weak messageHost] in
                switch preview {
                case "community":
                    self?.selectedTab = self?.appTabs[0]
                    if let self, let community = self.viewModel.store.communities.first {
                        communityHost?.showDetail(
                            CommunityDetailController(community: community, store: self.viewModel.store)
                        )
                    }
                case "chat":
                    self?.selectedTab = self?.appTabs[1]
                    if let self, let conversation = self.viewModel.store.conversations.first {
                        messageHost?.showDetail(ChatController(conversation: conversation))
                    }
                case "shop": self?.selectedTab = self?.appTabs[2]
                case "profile": self?.selectedTab = self?.appTabs[3]
                default: break
                }
            }
        }
        #endif
    }
}
