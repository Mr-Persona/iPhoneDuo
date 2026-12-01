import Foundation

final class MainTabViewModel {
    // 根页面共用一个仓库，跨页面数据保持一致。
    let store = DemoStore()
}
