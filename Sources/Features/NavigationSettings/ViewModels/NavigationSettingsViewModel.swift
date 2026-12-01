import UIKit

final class NavigationSettingsViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    var onSelect: ((NavigationSettingsAction) -> Void)?
    private let selectedStyle: CommunityNavigationStyle
    private(set) var styles: [CommunityNavigationStyle] = []
    init(selectedStyle: CommunityNavigationStyle) {
        self.selectedStyle = selectedStyle
    }

    func load() {
        styles = CommunityNavigationStyle.allCases
        onChange?()
    }

    func count(in section: Int) -> Int {
        section == 0 ? styles.count : 1
    }

    func option(at indexPath: IndexPath) -> NavigationSettingsOption {
        if indexPath.section == 1 {
            return NavigationSettingsOption(
                title: "Demo · 只显示我的",
                subtitle: "保留当前页面，只显示“我的”展开按钮。",
                isSelected: false,
                isDemo: true
            )
        }
        let style = styles[indexPath.row]
        return NavigationSettingsOption(
            title: style.title,
            subtitle: style.subtitle,
            isSelected: style == selectedStyle,
            isDemo: false
        )
    }

    func select(at indexPath: IndexPath) {
        onSelect?(indexPath.section == 1 ? .collapseTabs : .style(styles[indexPath.row]))
    }
}
