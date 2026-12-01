import SnapKit
import UIKit

final class CommunityDetailController: ScrollPageController, UIGestureRecognizerDelegate {
    private let viewModel: CommunityDetailViewModel
    private var community: Community { viewModel.community }
    private lazy var titleDoubleTap: UITapGestureRecognizer = {
        let gesture = UITapGestureRecognizer(target: self, action: #selector(printScreenMetrics))
        gesture.numberOfTapsRequired = 2
        gesture.cancelsTouchesInView = false
        gesture.delegate = self
        return gesture
    }()

    private lazy var communityNameLabel = label("", style: .title1)
    private lazy var memberLabel = label("", style: .subheadline, color: .secondaryLabel)
    private lazy var subtitleLabel = label("", style: .headline, color: Palette.accent)
    private lazy var announcementLabel = label("", style: .subheadline)
    private lazy var eventLabel = label("", style: .title3)
    private lazy var communityAvatar = AvatarView(emoji: "", color: Palette.accent, size: 62)
    private lazy var postsStack = vertical([], spacing: 14)

    init(community: Community, store: DemoStore) {
        viewModel = CommunityDetailViewModel(community: community, store: store)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private lazy var hero: CardView = {
        let hero = CardView(
            [
                horizontal([communityAvatar, vertical([communityNameLabel, memberLabel], spacing: 5)]),
                subtitleLabel,
            ],
            inset: 22
        )
        hero.backgroundColor = Palette.accent.withAlphaComponent(0.09)
        return hero
    }()

    private lazy var announcementTitle = horizontal([
        label("📌"), label("社区公告", style: .headline), UIView(), label("置顶", style: .caption1, color: .systemOrange),
    ])
    private lazy var announcement: CardView = {
        let announcement = CardView([
            announcementTitle, announcementLabel, label("社区服务中心 · 今天 09:00", style: .caption1, color: .secondaryLabel),
        ])
        announcement.accessibilityIdentifier = "community.announcement"
        return announcement
    }()

    private lazy var event = CardView([
        label("社区消息", style: .headline), eventLabel,
        label("周末见面，让邻里关系更近一点。", style: .subheadline, color: .secondaryLabel),
    ])
    private lazy var boardTitle = horizontal([
        label("邻里留言板", style: .title2), UIView(), label("真实的生活，小小的分享", style: .caption1, color: .secondaryLabel),
    ])

    private lazy var navigationSettingsButton: UIBarButtonItem = {
        let button = UIBarButtonItem(
            title: "设置导航栏",
            style: .plain,
            target: self,
            action: #selector(showNavigationSettings)
        )
        button.accessibilityIdentifier = "community.navigationSettings"
        return button
    }()

    private lazy var composeButton = UIBarButtonItem(
        title: "留言",
        image: UIImage(systemName: "square.and.pencil"),
        primaryAction: UIAction { [weak self] _ in
            self?.compose()
        }
    )

    private lazy var dutyPhoneButton = UIBarButtonItem(
        title: "值班电话",
        image: UIImage(systemName: "phone"),
        primaryAction: UIAction { [weak self] _ in
            self?.showInfo(title: "社区值班室", message: "服务时间：每天 08:00—22:00。此处为演示入口。")
        }
    )

    private lazy var repairButton = UIBarButtonItem(
        title: "报修",
        image: UIImage(systemName: "wrench.and.screwdriver"),
        primaryAction: UIAction { [weak self] _ in
            self?.showInfo(title: "社区报修", message: "可登记公共照明、电梯及楼道设施问题。此处为演示入口。")
        }
    )

    private lazy var visitorButton = UIBarButtonItem(
        title: "访客登记",
        image: UIImage(systemName: "person.badge.plus"),
        primaryAction: UIAction { [weak self] _ in
            self?.showInfo(title: "访客登记", message: "可为来访亲友预约入园。此处为演示入口。")
        }
    )

    private lazy var deliveryButton = UIBarButtonItem(
        title: "快递代收",
        image: UIImage(systemName: "shippingbox"),
        primaryAction: UIAction { [weak self] _ in
            self?.showInfo(title: "快递代收", message: "服务中心提供临时快递代收。此处为演示入口。")
        }
    )

    private lazy var parkingButton = UIBarButtonItem(
        title: "车位登记",
        image: UIImage(systemName: "car"),
        primaryAction: UIAction { [weak self] _ in
            self?.showInfo(title: "车位登记", message: "可登记临时停车需求。此处为演示入口。")
        }
    )

    private lazy var serviceMenu: UIMenu = {
        let delivery = UIAction(title: "快递代收", image: UIImage(systemName: "shippingbox")) { [weak self] _ in
            self?.showInfo(title: "快递代收", message: "服务中心提供临时快递代收。此处为演示入口。")
        }
        let parking = UIAction(title: "车位登记", image: UIImage(systemName: "car")) { [weak self] _ in
            self?.showInfo(title: "车位登记", message: "可登记临时停车需求。此处为演示入口。")
        }
        let activity = UIAction(title: "活动报名", image: UIImage(systemName: "calendar.badge.plus")) { [weak self] _ in
            self?.showInfo(title: "活动报名", message: "查看并报名本社区的邻里活动。此处为演示入口。")
        }
        return UIMenu(children: [delivery, parking, activity])
    }()

    private lazy var serviceButton = UIBarButtonItem(
        title: "便民服务",
        image: UIImage(systemName: "ellipsis.circle"),
        primaryAction: nil,
        menu: serviceMenu
    )

    override func setupUI() {
        super.setupUI()
        applyNavigationStyle()
        stack.addArrangedSubview(hero)
        stack.addArrangedSubview(announcement)
        stack.addArrangedSubview(event)
        stack.addArrangedSubview(boardTitle)
        stack.addArrangedSubview(postsStack)
    }

    override func loadData() {
        super.loadData()
        title = community.name
        communityAvatar.configure(emoji: community.emoji, color: Palette.accent)
        communityNameLabel.text = community.name
        memberLabel.text = "\(community.members) 位邻居的生活圈"
        subtitleLabel.text = community.subtitle
        announcementLabel.text = community.announcement
        eventLabel.text = community.event
        viewModel.onPostsChange = { [weak self] in self?.renderPosts() }
        viewModel.onNavigationStyleChange = { [weak self] in self?.applyNavigationStyle() }
        viewModel.load()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.navigationBar.addGestureRecognizer(titleDoubleTap)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        titleDoubleTap.view?.removeGestureRecognizer(titleDoubleTap)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let navigation = navigationController, navigation.topViewController === self else { return false }
        let bar = navigation.navigationBar
        return containsTitle(at: touch.location(in: bar), in: bar, navigationBar: bar)
    }

    // 只识别系统标题区域，保留原生标题排列，不拦截导航按钮。
    private func containsTitle(at point: CGPoint, in candidate: UIView, navigationBar: UINavigationBar) -> Bool {
        guard !candidate.isHidden, candidate.alpha > 0 else { return false }
        if let label = candidate as? UILabel, label.text == community.name {
            return label.bounds.insetBy(dx: -8, dy: -8).contains(navigationBar.convert(point, to: label))
        }
        return candidate.subviews.contains { containsTitle(at: point, in: $0, navigationBar: navigationBar) }
    }

    @objc private func printScreenMetrics() {
        let window = view.window
        let scene = window?.windowScene
        let keyWindow = scene?.windows.first(where: \.isKeyWindow)
        let mainScreen = UIScreen.main
        let currentScreen = scene?.screen

        // UIScreen 不提供 safeAreaInsets，按屏幕匹配场景后读取对应 keyWindow。
        let mainScreenKeyWindow = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.screen === mainScreen }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)

        let mainScreenInsets = mainScreenKeyWindow.map { String(describing: $0.safeAreaInsets) } ?? "没有匹配的 keyWindow"
        let screenBounds = currentScreen.map { String(describing: $0.bounds) } ?? "页面尚未关联屏幕"
        let frameInScreen =
            currentScreen.map {
                String(describing: view.convert(view.bounds, to: $0.coordinateSpace))
            } ?? "页面尚未关联屏幕"

        print(
            """
            ===== 社区详情屏幕信息：\(community.name) =====
            当前场景 keyWindow: \(String(describing: keyWindow))
            当前页面 window: \(String(describing: window))
            keyWindow.frame: \(String(describing: keyWindow?.frame))
            keyWindow.bounds: \(String(describing: keyWindow?.bounds))
            UIScreen.main: \(mainScreen)
            UIScreen.main.frame: UIScreen 无 frame 属性，使用 coordinateSpace.bounds 查看屏幕坐标范围
            UIScreen.main.coordinateSpace.bounds: \(mainScreen.coordinateSpace.bounds)
            UIScreen.main.bounds: \(mainScreen.bounds)
            当前页面所属屏幕: \(String(describing: currentScreen))
            当前页面所属屏幕.bounds: \(screenBounds)
            当前页面 view.frame: \(view.frame)
            当前页面 view.bounds: \(view.bounds)
            当前页面视图在屏幕中的范围: \(frameInScreen)
            UIScreen.main 对应 keyWindow: \(String(describing: mainScreenKeyWindow))
            UIScreen.main 对应安全区（keyWindow.safeAreaInsets）: \(mainScreenInsets)
            当前页面 view.safeAreaInsets: \(view.safeAreaInsets)
            当前页面 window.safeAreaInsets: \(String(describing: window?.safeAreaInsets))
            ========================================
            """
        )
    }

    private func renderPosts() {
        postsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        viewModel.posts.forEach { postsStack.addArrangedSubview(CommunityPostView(viewModel: $0)) }
    }

    /// 一次性提交完整分组，避免清空按钮时产生零尺寸的中间布局。
    private func applyNavigationStyle() {
        let groups: [[UIBarButtonItem]]
        switch viewModel.navigationStyle {
        case .standard:
            groups = [[composeButton]]
        case .single:
            groups = [[dutyPhoneButton]]
        case .grouped:
            groups = [[repairButton, visitorButton]]
        case .menu:
            groups = [[serviceButton]]
        case .groupedThree:
            groups = [[dutyPhoneButton, repairButton, visitorButton]]
        case .groupedFour:
            groups = [[dutyPhoneButton, repairButton, visitorButton, deliveryButton]]
        case .groupedFive:
            groups = [[dutyPhoneButton, repairButton, visitorButton, deliveryButton, parkingButton]]
        case .singleAndGrouped:
            groups = [[dutyPhoneButton], [repairButton, visitorButton]]
        case .twoSinglesAndGroupedThree:
            groups = [[dutyPhoneButton], [deliveryButton], [repairButton, visitorButton, parkingButton]]
        }
        // 设置入口独立成组，所有样式统一使用 trailingItemGroups。
        navigationItem.trailingItemGroups = (groups + [[navigationSettingsButton]]).map {
            UIBarButtonItemGroup(barButtonItems: $0, representativeItem: nil)
        }
    }

    @objc private func showNavigationSettings() {
        let popup = PopupViewController(selectedStyle: viewModel.navigationStyle)
        popup.onSelectStyle = { [weak self] style in
            self?.viewModel.selectNavigationStyle(style)
        }
        popup.onRunTabCollapseDemo = { [weak self] in
            (self?.tabBarController as? MainTabController)?.collapseTabBar()
        }
        let navigation = UINavigationController(rootViewController: popup)
        navigation.modalPresentationStyle = .pageSheet

        if let sheet = navigation.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }

        present(navigation, animated: true)
    }

    private func compose() {
        let alert = UIAlertController(title: "给邻居留个言", message: community.name, preferredStyle: .alert)
        alert.addTextField {
            $0.placeholder = "分享一件社区里的小事…"
            $0.accessibilityIdentifier = "community.compose"
        }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(
            UIAlertAction(title: "发布", style: .default) { [weak self, weak alert] _ in
                guard let self,
                    let text = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                    !text.isEmpty
                else { return }
                viewModel.addPost(text)
                view.layoutIfNeeded()
                if let first = postsStack.arrangedSubviews.first {
                    scroll.scrollRectToVisible(
                        first.convert(first.bounds, to: scroll).insetBy(dx: 0, dy: -12),
                        animated: true
                    )
                }
            }
        )
        present(alert, animated: true)
    }
}
