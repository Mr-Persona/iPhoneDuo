import UIKit

/// 页面加载顺序：构建视图层级 → 安装约束 → 绑定初始数据。
class BaseViewController: UIViewController {
    final override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Palette.background
        setupUI()
        makeConstraints()
        loadData()
    }

    /// 添加子视图、配置导航项及交互。
    func setupUI() {}

    /// 安装初始布局约束。
    func makeConstraints() {}

    /// 加载或绑定页面的初始数据。
    func loadData() {}
}
