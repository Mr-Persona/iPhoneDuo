import Foundation

final class ShopProductDetailViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    let product: ShopProduct
    private(set) var addedToCart = false
    var cartTitle: String { addedToCart ? "已加入购物袋" : "加入购物袋" }
    init(product: ShopProduct) {
        self.product = product
    }

    func load() {
        onChange?()
    }

    func addToCart() {
        guard !addedToCart else { return }
        addedToCart = true
        onChange?()
    }
}
