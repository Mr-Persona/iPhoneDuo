import Foundation

final class CommunityListViewModel {
    // 页面先绑定回调，再调用 load()，避免遗漏首次刷新。
    var onChange: (() -> Void)?
    let communities: [Community]
    private(set) var filtered: [Community] = []

    init(communities: [Community]) {
        self.communities = communities
    }

    func load() {
        search("")
    }

    func search(_ keyword: String) {
        let query = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        filtered = query.isEmpty ? communities : communities.filter { $0.name.localizedCaseInsensitiveContains(query) }
        onChange?()
    }

    static func makeDemoCommunities(residents: [Resident]) -> [Community] {
        let names = ["七里社区", "华谷社区", "领花社区", "梦鼎山社区", "云栖社区", "溪岸社区", "南风社区", "星河社区"]
        let subtitles = ["树荫下的慢生活", "一起把日子过成花", "转角遇见好邻居", "山脚下的小确幸", "城市里的小森林", "沿着河岸散个步", "有风，也有好朋友", "收集平凡的闪光时刻"]
        let emoji = ["🌳", "🌷", "🌼", "⛰️", "🌿", "🌊", "🍃", "✨"]
        let announcements = [
            "周六上午 9:00，中心花园开展旧物交换，欢迎带上闲置好物。", "本周日社区花市开放，住户凭门牌可领取一盆绿植。", "地下停车场清洁安排在周三上午，请提前移动车辆。",
            "登山步道本周恢复开放，雨后路滑，请注意安全。", "社区图书角新增 80 本好书，欢迎大家来交换阅读。", "河岸夜跑活动周五 19:30 集合，记得携带饮用水。",
            "周末露天电影投票开始，快来选出你最想看的电影。", "冬日邻里节报名中，手作、音乐和热饮都已准备好。",
        ]
        let events = [
            "旧物交换 · 让好物再相遇", "阳台花园 · 一起种春天", "邻里早餐 · 热乎乎的相聚", "周末登山 · 山野来信", "读书分享 · 交换一个故事", "河畔夜跑 · 与晚风同行",
            "露天电影 · 星光放映室", "冬日手作 · 把温暖带回家",
        ]
        let texts = [
            "傍晚的花园太好看了，有空一起散步呀 🌅", "楼下新开的咖啡店不错，推荐桂花拿铁！☕️", "有邻居周末想一起打羽毛球吗？新手也欢迎～", "今天遇到帮忙搬快递的邻居，谢谢你的善意。",
            "家里的薄荷长得太快了，想要枝条的邻居可以来拿 🌱", "准备组织亲子绘本共读，有兴趣的家长留言吧。", "刚出炉的面包多做了一份，分享给隔壁的朋友 🥐", "推荐一条安静的散步路线，沿路能看到很多小鸟。",
        ]
        return names.indices.map { index in
            let posts = texts.shuffled().prefix(5).enumerated().map { offset, text in
                CommunityPost(
                    resident: residents.randomElement() ?? residents[0],
                    text: text,
                    time: "\(index + 1)号楼 · \((offset + 1) * 8)分钟前",
                    likes: Int.random(in: 2...48)
                )
            }
            return Community(
                id: index,
                name: names[index],
                subtitle: subtitles[index],
                emoji: emoji[index],
                members: 328 + index * 73,
                announcement: announcements[index],
                event: events[index],
                posts: posts
            )
        }
    }
}
