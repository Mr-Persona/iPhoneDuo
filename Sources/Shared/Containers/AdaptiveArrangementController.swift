import SnapKit
import UIKit

/// Arrangement 负责排列；宿主在尺寸变化时将原详情实例迁移到主栈或右列导航。
final class AdaptiveArrangementController: UIArrangementViewController {
    private let primary: UIViewController
    private let placeholderKind: PlaceholderController.Kind
    private lazy var placeholder = PlaceholderController(kind: placeholderKind)
    private lazy var detailNavigation = UINavigationController(rootViewController: placeholder)
    private var isWide = false
    private var updateScheduled = false
    private var waitingForTransition = false

    init(primary: UIViewController, title: String, placeholder kind: PlaceholderController.Kind) {
        self.primary = primary
        placeholderKind = kind
        super.init()
        self.title = title
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        makeConstraints()
        loadData()
    }

    private func setupUI() {
        view.backgroundColor = Palette.background
        setViewController(primary, for: .primary, animated: false)
        updateArrangement(UISplitArrangement().axes(.horizontal), animated: false)
    }

    // Arrangement 负责子控制器布局，无需额外添加边缘约束。
    private func makeConstraints() {}

    private func loadData() {
        scheduleLayoutUpdate()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(isWide, animated: false)
        scheduleLayoutUpdate()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        scheduleLayoutUpdate()
    }

    /// 合并本轮布局通知，下一轮主线程再执行迁栈。
    func scheduleLayoutUpdate() {
        guard !updateScheduled else { return }
        updateScheduled = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            updateScheduled = false
            updateLayoutIfNeeded()
        }
    }

    private func updateLayoutIfNeeded() {
        guard let navigation = navigationController, navigation.viewIfLoaded?.window != nil else { return }
        // 按当前窗口宽度和尺寸类别判断，不依赖机型或主屏幕尺寸。
        let wide = navigation.view.bounds.width >= 760 && navigation.traitCollection.horizontalSizeClass == .regular
        guard wide != isWide else { return }
        // 等导航转场完成后再迁栈，避免同时修改导航路径。
        if let transition = navigation.transitionCoordinator {
            guard !waitingForTransition else { return }
            waitingForTransition = true
            let accepted = transition.animate(alongsideTransition: nil) { [weak self] _ in
                self?.waitingForTransition = false
                self?.scheduleLayoutUpdate()
            }
            if accepted { return }
            waitingForTransition = false
        }
        isWide = wide
        if wide {
            // 先从主栈移除，再把同一批页面实例放入右列。
            let pages = Array(navigation.viewControllers.dropFirst())
            navigation.setViewControllers([self], animated: false)
            if !pages.isEmpty { detailNavigation.setViewControllers(pages, animated: false) }
            setViewController(detailNavigation, for: .secondary, animated: false)
        } else {
            // 占位页不迁移；真实详情先退出右列，再按原顺序放回主栈。
            let pages = detailNavigation.viewControllers.filter { $0 !== placeholder }
            detailNavigation.setViewControllers([placeholder], animated: false)
            setViewController(nil, for: .secondary, animated: false)
            navigation.setViewControllers([self] + pages, animated: false)
        }
        var arrangement = UISplitArrangement().axes(.horizontal)
        if wide {
            var properties = arrangement.defaultViewProperties
            // 首选宽度仅用于平展布局；不限制最大宽度，允许系统在半折叠时将两列分配到折线两侧。
            properties.width.preferred = .absolute(330)
            arrangement.setViewProperties(properties, for: .primary)
        }
        updateArrangement(arrangement, animated: false)
        navigation.setNavigationBarHidden(wide, animated: false)
    }

    /// 双列替换右列内容，单列沿主导航继续 push。
    func showDetail(_ detail: UIViewController) {
        if isWide {
            detailNavigation.setViewControllers([detail], animated: false)
        } else {
            navigationController?.pushViewController(detail, animated: true)
        }
    }
}
