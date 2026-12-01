import SnapKit
import UIKit

final class Conversation {
    let id: Int
    let person: Resident
    let status: String
    let unread: Int
    var messages: [ChatMessage]
    var draft = ""
    init(id: Int, person: Resident, status: String, unread: Int, messages: [ChatMessage]) {
        self.id = id
        self.person = person
        self.status = status
        self.unread = unread
        self.messages = messages
    }
}
