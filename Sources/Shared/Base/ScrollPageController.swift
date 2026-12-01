import SnapKit
import UIKit

class ScrollPageController: BaseViewController {
    lazy var scroll: UIScrollView = {
        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        return scroll
    }()
    lazy var stack = vertical([], spacing: 18)

    override func setupUI() {
        super.setupUI()
        view.addSubview(scroll)
        scroll.addSubview(stack)
    }

    override func makeConstraints() {
        super.makeConstraints()
        scroll.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
        stack.snp.makeConstraints {
            $0.edges.equalTo(scroll.contentLayoutGuide).inset(20)
            $0.width.equalTo(scroll.frameLayoutGuide).offset(-40)
        }
    }

    func showInfo(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道了", style: .default))
        present(alert, animated: true)
    }
}
