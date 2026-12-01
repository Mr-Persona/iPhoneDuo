import Foundation

final class ChatViewModel {
    var onMessagesChange: (() -> Void)?
    var onDraftChange: (() -> Void)?
    private let conversation: Conversation
    private lazy var formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    var person: Resident { conversation.person }
    var status: String { conversation.status }
    var messages: [ChatMessage] { conversation.messages }
    var draft: String { conversation.draft }
    var canSend: Bool { !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    init(conversation: Conversation) {
        self.conversation = conversation
    }

    func load() {
        onDraftChange?()
        onMessagesChange?()
    }

    func updateDraft(_ text: String) {
        conversation.draft = text
        onDraftChange?()
    }

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        conversation.messages.append(ChatMessage(text: text, outgoing: true, time: formatter.string(from: Date())))
        conversation.draft = ""
        onDraftChange?()
        onMessagesChange?()
    }
}
