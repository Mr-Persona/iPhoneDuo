import Foundation

struct NavigationSettingsOption {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let isDemo: Bool
}

enum NavigationSettingsAction {
    case style(CommunityNavigationStyle)
    case collapseTabs
}
