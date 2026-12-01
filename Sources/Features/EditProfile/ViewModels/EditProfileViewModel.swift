import Combine
import Foundation

final class EditProfileViewModel: ObservableObject {
    @Published var draft: EditableProfile
    let avatars = ["🧑🏻‍🎨", "👩🏻", "🧑🏻", "👩🏼", "🧔🏻", "👨🏻", "👩🏽", "🐱"]
    private let onSave: (EditableProfile) -> Void
    var canSave: Bool { !draft.nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    init(profile: EditableProfile, onSave: @escaping (EditableProfile) -> Void) {
        draft = profile
        self.onSave = onSave
    }

    func limitNickname() {
        if draft.nickname.count > 20 { draft.nickname = String(draft.nickname.prefix(20)) }
    }

    func limitBiography() {
        if draft.biography.count > 120 { draft.biography = String(draft.biography.prefix(120)) }
    }

    func save() -> Bool {
        draft.nickname = draft.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.biography = draft.biography.trimmingCharacters(in: .whitespacesAndNewlines)
        guard canSave else { return false }
        onSave(draft)
        return true
    }
}
