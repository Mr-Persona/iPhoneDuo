import SnapKit
import UIKit

/// 每个 Tab 持有独立主导航。详情覆盖根页面时，仍通过导航容器通知 Arrangement 更新尺寸。
final class DemoNavigationController: UINavigationController {
    private var previousSize = CGSize.zero
    override func viewDidLoad() {
        super.viewDidLoad()
        registerForTraitChanges([UITraitHorizontalSizeClass.self]) {
            (controller: DemoNavigationController, _: UITraitCollection) in
            (controller.viewControllers.first as? AdaptiveArrangementController)?.scheduleLayoutUpdate()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard previousSize != view.bounds.size else { return }
        previousSize = view.bounds.size
        (viewControllers.first as? AdaptiveArrangementController)?.scheduleLayoutUpdate()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
    }
}
