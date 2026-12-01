import SnapKit
import UIKit

enum CommunityNavigationStyle: CaseIterable {
    case single
    case grouped
    case menu
    case groupedThree
    case groupedFour
    case groupedFive
    case singleAndGrouped
    case twoSinglesAndGroupedThree
    case standard

    var title: String {
        switch self {
        case .standard:
            return "默认操作"
        case .single:
            return "单个按钮 · 值班电话"
        case .grouped:
            return "按钮分组 · 报修与访客"
        case .menu:
            return "菜单按钮 · 便民服务"
        case .groupedThree:
            return "三个按钮分组 · 电话、报修与访客"
        case .groupedFour:
            return "四个按钮分组 · 增加快递代收"
        case .groupedFive:
            return "五个按钮分组 · 增加车位登记"
        case .singleAndGrouped:
            return "独立按钮 + 双按钮分组"
        case .twoSinglesAndGroupedThree:
            return "两个独立按钮 + 三个按钮分组"
        }
    }

    var subtitle: String {
        switch self {
        case .standard:
            return "恢复社区留言入口。"
        case .single:
            return "显示带图标和标题的值班电话按钮。"
        case .grouped:
            return "将报修与访客登记两个操作放在同一个分组中。"
        case .menu:
            return "点击便民服务，展开快递代收、车位登记和活动报名菜单。"
        case .groupedThree:
            return "将值班电话、报修和访客登记三个操作放在同一个分组中。"
        case .groupedFour:
            return "将值班电话、报修、访客登记和快递代收放在同一个分组中。"
        case .groupedFive:
            return "将值班电话、报修、访客登记、快递代收和车位登记放在同一个分组中。"
        case .singleAndGrouped:
            return "值班电话独立显示，报修和访客登记放在另一个分组中。"
        case .twoSinglesAndGroupedThree:
            return "值班电话、快递代收各自独立，报修、访客登记和车位登记组成一个分组。"
        }
    }
}
