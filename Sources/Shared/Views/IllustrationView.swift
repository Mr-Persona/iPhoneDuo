import SnapKit
import UIKit

/// 原生绘制占位插画，无需远程图片或网络请求。
final class IllustrationView: UIView {
    private let symbol: String
    private let color: UIColor
    init(symbol: String, color: UIColor = Palette.accent) {
        self.symbol = symbol
        self.color = color
        super.init(frame: .zero)
        isOpaque = false
        backgroundColor = .clear
        isAccessibilityElement = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        let context = UIGraphicsGetCurrentContext()
        let side = min(rect.width, rect.height)
        let origin = CGPoint(x: rect.midX - side / 2, y: rect.midY - side / 2)
        let circle = CGRect(origin: origin, size: CGSize(width: side, height: side)).insetBy(dx: 12, dy: 12)
        color.withAlphaComponent(0.07).setFill()
        UIBezierPath(ovalIn: circle).fill()
        UIColor.systemOrange.withAlphaComponent(0.3).setFill()
        UIBezierPath(ovalIn: CGRect(x: circle.maxX - 30, y: circle.minY + 13, width: 23, height: 23)).fill()
        let config = UIImage.SymbolConfiguration(pointSize: side * 0.39, weight: .light)
        let image = UIImage(systemName: symbol, withConfiguration: config)?.withTintColor(
            color,
            renderingMode: .alwaysOriginal
        )
        if let image {
            let size = image.size
            image.draw(
                in: CGRect(
                    x: rect.midX - size.width / 2,
                    y: rect.midY - size.height / 2,
                    width: size.width,
                    height: size.height
                )
            )
        }
        context?.setStrokeColor(color.withAlphaComponent(0.18).cgColor)
        context?.setLineWidth(1.5)
        context?.strokeEllipse(in: circle.insetBy(dx: -9, dy: -9))
    }
}
