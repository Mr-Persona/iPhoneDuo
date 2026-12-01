import UIKit

final class NavigationSettingsCell: UITableViewCell {
    func configure(_ option: NavigationSettingsOption) {
        var content = defaultContentConfiguration()
        content.text = option.title
        content.secondaryText = option.subtitle
        content.image = option.isDemo ? UIImage(systemName: "person.crop.circle") : nil
        content.textProperties.numberOfLines = 0
        content.secondaryTextProperties.numberOfLines = 0
        contentConfiguration = content
        accessoryType = option.isDemo ? .disclosureIndicator : option.isSelected ? .checkmark : .none
    }
}
