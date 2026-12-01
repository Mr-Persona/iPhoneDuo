import SwiftUI

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: EditProfileViewModel
    @ScaledMetric(relativeTo: .title) private var avatarSize: CGFloat = 64

    init(profile: EditableProfile, onSave: @escaping (EditableProfile) -> Void) {
        // 编辑独立草稿，取消时不影响 UIKit 主页的数据。
        _viewModel = StateObject(wrappedValue: EditProfileViewModel(profile: profile, onSave: onSave))
    }

    var body: some View {
        NavigationStack {
            Form {
                avatarSection
                Section("基本资料") {
                    TextField("输入昵称", text: $viewModel.draft.nickname)
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("profile.edit.nickname")
                    Text("昵称最多 20 个字")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Section {
                    TextEditor(text: $viewModel.draft.biography)
                        .frame(minHeight: 100)
                        .accessibilityLabel("个人简介")
                        .accessibilityIdentifier("profile.edit.biography")
                    HStack {
                        Spacer()
                        Text("\(viewModel.draft.biography.count)/120")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("个人简介")
                }
                Section("账号信息") {
                    LabeledContent("ID", value: viewModel.draft.identifier)
                    LabeledContent("IP 属地", value: viewModel.draft.location)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveProfile()
                    }
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("profile.edit.save")
                }
            }
            .tint(Color(uiColor: Palette.accent))
            .onChange(of: viewModel.draft.nickname) { _, _ in
                viewModel.limitNickname()
            }
            .onChange(of: viewModel.draft.biography) { _, _ in
                viewModel.limitBiography()
            }
        }
    }

    private var avatarSection: some View {
        Section {
            VStack(spacing: 20) {
                Text(viewModel.draft.avatar)
                    .font(.system(size: avatarSize))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .accessibilityLabel("当前头像")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 52))], spacing: 12) {
                    ForEach(viewModel.avatars, id: \.self) { avatar in
                        Button {
                            viewModel.draft.avatar = avatar
                        } label: {
                            Text(avatar)
                                .font(.title)
                                .frame(minWidth: 44, minHeight: 44)
                                .frame(maxWidth: .infinity)
                                .background(
                                    viewModel.draft.avatar == avatar
                                        ? Color(uiColor: Palette.accent).opacity(0.15) : .clear,
                                    in: RoundedRectangle(cornerRadius: 12)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("头像 \(avatar)")
                        .accessibilityAddTraits(viewModel.draft.avatar == avatar ? .isSelected : [])
                    }
                }
            }
            .padding(.vertical, 8)
        } header: {
            Text("选择头像")
        }
    }

    private func saveProfile() {
        if viewModel.save() { dismiss() }
    }
}
