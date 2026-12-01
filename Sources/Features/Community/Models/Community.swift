import SnapKit
import UIKit

struct Community {
    let id: Int
    let name: String
    let subtitle: String
    let emoji: String
    let members: Int
    let announcement: String
    let event: String
    let posts: [CommunityPost]
}
