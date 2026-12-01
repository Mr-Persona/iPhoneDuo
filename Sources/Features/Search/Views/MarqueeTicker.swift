import SnapKit
import UIKit

// CADisplayLink 强持有 target，通过弱代理避免循环引用。
final class MarqueeTicker: NSObject {
    weak var owner: HotSearchMarqueeView?

    init(owner: HotSearchMarqueeView) {
        self.owner = owner
    }

    @objc func tick(_ link: CADisplayLink) {
        owner?.advance(link)
    }
}
