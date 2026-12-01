import UIKit

final class RecordCell: UITableViewCell {
    func configure(title: String, subtitle: String, symbol: String) {
        var content = defaultContentConfiguration()
        content.text = title
        content.secondaryText = subtitle
        content.image = UIImage(systemName: symbol)
        content.imageProperties.tintColor = Palette.accent
        contentConfiguration = content
        accessoryType = .disclosureIndicator
    }
}
