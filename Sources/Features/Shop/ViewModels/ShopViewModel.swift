import UIKit

final class ShopViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    private var allProducts: [ShopProduct] = []
    private(set) var products: [ShopProduct] = []
    private(set) var selectedCategory = "全部"
    private var keyword = ""
    var resultTitle: String {
        selectedCategory == "全部" && keyword.isEmpty ? "猜你喜欢" : "精选好物 · \(products.count) 件"
    }

    func load() {
        allProducts = makeProducts()
        filter()
    }

    func selectCategory(_ category: String) {
        selectedCategory = category
        filter()
    }

    func search(_ text: String) {
        keyword = text.trimmingCharacters(in: .whitespacesAndNewlines)
        filter()
    }

    private func filter() {
        products = allProducts.filter {
            (selectedCategory == "全部" || $0.category == selectedCategory)
                && (keyword.isEmpty || ($0.name + $0.introduction).localizedCaseInsensitiveContains(keyword))
        }
        onChange?()
    }

    let categories = ["全部", "生鲜", "烘焙", "家居", "数码", "绿植", "运动", "零食"]
    let symbols = [
        "square.grid.2x2.fill", "carrot.fill", "birthday.cake.fill", "house.fill", "headphones", "leaf.fill",
        "figure.run", "bag.fill",
    ]

    private func makeProducts() -> [ShopProduct] {
        return [
            ShopProduct(
                name: "当季阳光鲜橙 5 斤装",
                introduction: "清甜多汁，产地直达",
                price: "19.9",
                category: "生鲜",
                emoji: "🍊",
                badge: "邻里团购",
                color: .systemOrange
            ),
            ShopProduct(
                name: "每日鲜烤黄油可颂",
                introduction: "层层酥香，早餐好搭档",
                price: "12.8",
                category: "烘焙",
                emoji: "🥐",
                badge: "今日特惠",
                color: .systemYellow
            ),
            ShopProduct(
                name: "简约陶瓷早餐杯",
                introduction: "温柔奶油色，盛放小日常",
                price: "29.9",
                category: "家居",
                emoji: "☕️",
                badge: "人气好物",
                color: .systemBrown
            ),
            ShopProduct(
                name: "轻巧无线蓝牙耳机",
                introduction: "通勤、散步都轻松",
                price: "89",
                category: "数码",
                emoji: "🎧",
                badge: "限时直降",
                color: .systemPurple
            ),
            ShopProduct(
                name: "桌面小森林盆栽",
                introduction: "给书桌添一点绿意",
                price: "15.8",
                category: "绿植",
                emoji: "🪴",
                badge: "邻居推荐",
                color: .systemGreen
            ),
            ShopProduct(
                name: "轻量缓震日常跑鞋",
                introduction: "和邻居一起跑向好状态",
                price: "129",
                category: "运动",
                emoji: "👟",
                badge: "本周上新",
                color: .systemBlue
            ),
            ShopProduct(
                name: "每日坚果分享装",
                introduction: "独立小包装，随手补充能量",
                price: "25.9",
                category: "零食",
                emoji: "🥜",
                badge: "热卖精选",
                color: .systemOrange
            ),
            ShopProduct(
                name: "农场鲜蔬组合箱",
                introduction: "四季时蔬，今天也好好吃饭",
                price: "22.9",
                category: "生鲜",
                emoji: "🥬",
                badge: "新鲜到家",
                color: .systemTeal
            ),
            ShopProduct(
                name: "手作草莓奶油蛋糕",
                introduction: "给平凡的一天加点甜",
                price: "39",
                category: "烘焙",
                emoji: "🍰",
                badge: "附近好店",
                color: .systemPink
            ),
            ShopProduct(
                name: "柔软亲肤午睡靠枕",
                introduction: "沙发上的安心小角落",
                price: "35.8",
                category: "家居",
                emoji: "🛋️",
                badge: "品质优选",
                color: .systemIndigo
            ),
            ShopProduct(
                name: "阳台养花入门套装",
                introduction: "种下春天，等花慢慢开",
                price: "32",
                category: "绿植",
                emoji: "🌷",
                badge: "社区同款",
                color: .systemPink
            ),
            ShopProduct(
                name: "户外随行保温水杯",
                introduction: "登山、夜跑，随时补水",
                price: "49.9",
                category: "运动",
                emoji: "🧃",
                badge: "口碑好物",
                color: .systemCyan
            ),
        ]
    }
}
