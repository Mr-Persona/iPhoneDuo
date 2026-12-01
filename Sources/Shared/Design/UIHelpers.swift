import SnapKit
import UIKit

func label(_ text: String, style: UIFont.TextStyle = .body, color: UIColor = .label) -> UILabel {
    let view = UILabel()
    view.text = text
    view.font = .preferredFont(forTextStyle: style)
    view.adjustsFontForContentSizeCategory = true
    view.textColor = color
    view.numberOfLines = 0
    return view
}

func vertical(_ views: [UIView], spacing: CGFloat = 12) -> UIStackView {
    let stack = UIStackView(arrangedSubviews: views)
    stack.axis = .vertical
    stack.spacing = spacing
    return stack
}

func horizontal(_ views: [UIView], spacing: CGFloat = 10) -> UIStackView {
    let stack = UIStackView(arrangedSubviews: views)
    stack.axis = .horizontal
    stack.spacing = spacing
    stack.alignment = .center
    return stack
}
