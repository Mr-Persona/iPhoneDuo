import SnapKit
import SwiftUI
import UIKit

final class ProfileController: ScrollPageController {
    private let viewModel = ProfileViewModel()
    private lazy var biographyLabel = label("", style: .subheadline)
    private lazy var nickname = label("", style: .title1)
    private lazy var gallery = vertical([], spacing: 14)
    private lazy var filter: UISegmentedControl = {
        let filter = UISegmentedControl(items: ["我的笔记", "收藏", "赞过"])
        filter.selectedSegmentIndex = 0
        filter.accessibilityIdentifier = "profile.filter"
        filter.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                viewModel.selectFilter(filter.selectedSegmentIndex)
            },
            for: .valueChanged
        )
        return filter
    }()

    private lazy var avatar = AvatarView(emoji: "", color: Palette.accent, size: 82)
    private lazy var identifierLabel = label("", style: .subheadline, color: .secondaryLabel)
    private lazy var locationLabel = label("", style: .caption1, color: .secondaryLabel)
    private lazy var metadata = vertical(
        [
            nickname, identifierLabel, locationLabel,
        ],
        spacing: 7
    )
    private lazy var hero: CardView = {
        let hero = CardView(
            [
                horizontal([avatar, metadata], spacing: 18),
                biographyLabel,
                horizontal(viewModel.statistics.map { stat($0.value, $0.title) }, spacing: 20),
            ],
            spacing: 22,
            inset: 22
        )
        hero.backgroundColor = Palette.accent.withAlphaComponent(0.07)
        return hero
    }()

    private lazy var edit: UIButton = {
        let edit = UIButton(type: .system)
        var config = UIButton.Configuration.borderedTinted()
        config.title = "编辑资料"
        config.cornerStyle = .capsule
        edit.configuration = config
        edit.addAction(UIAction { [weak self] _ in self?.editProfile() }, for: .touchUpInside)
        return edit
    }()

    private lazy var shortcuts: UIStackView = {
        let shortcuts = horizontal(
            viewModel.shortcuts.map {
                shortcut($0.title, icon: $0.icon, items: $0.items)
            },
            spacing: 10
        )
        shortcuts.distribution = .fillEqually
        return shortcuts
    }()

    override func setupUI() {
        super.setupUI()
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "设置",
            image: UIImage(systemName: "gearshape"),
            primaryAction: UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(
                    RecordsController(title: "设置", items: self?.viewModel.settingsItems ?? []),
                    animated: true
                )
            }
        )
        stack.addArrangedSubview(hero)
        stack.addArrangedSubview(edit)
        stack.addArrangedSubview(shortcuts)
        stack.addArrangedSubview(filter)
        stack.addArrangedSubview(gallery)
    }

    override func makeConstraints() {
        super.makeConstraints()
        edit.snp.makeConstraints {
            $0.height.greaterThanOrEqualTo(44)
        }
    }

    override func loadData() {
        super.loadData()
        title = "我的"
        viewModel.onChange = { [weak self] in
            self?.updateProfileUI()
            self?.renderGallery()
        }
        viewModel.load()
    }

    private func stat(_ count: String, _ title: String) -> UIView {
        let top = label(count, style: .title3)
        let bottom = label(title, style: .caption1, color: .secondaryLabel)
        return vertical([top, bottom], spacing: 4)
    }

    private func shortcut(_ title: String, icon: String, items: [String]) -> UIButton {
        let button = UIButton(type: .system)
        var config = UIButton.Configuration.plain()
        config.title = title
        config.image = UIImage(systemName: icon)
        config.imagePlacement = .top
        config.imagePadding = 12
        config.baseForegroundColor = Palette.accent
        config.contentInsets = NSDirectionalEdgeInsets(top: 20, leading: 6, bottom: 20, trailing: 6)
        button.configuration = config
        button.backgroundColor = Palette.card
        button.layer.cornerRadius = 20
        button.accessibilityIdentifier = "profile.\(title)"
        button.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(
                    RecordsController(title: title, items: items),
                    animated: true
                )
            },
            for: .touchUpInside
        )
        return button
    }

    private func renderGallery() {
        gallery.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let entries = viewModel.visibleNotes
        for start in stride(from: 0, to: entries.count, by: 2) {
            let cards = entries[start..<min(start + 2, entries.count)].map { entry -> UIView in
                let card = NoteCardView(
                    emoji: entry.emoji,
                    title: entry.title,
                    color: entry.color,
                    likes: 112 + start * 17,
                    author: viewModel.profile.nickname
                )
                card.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openNote(_:))))
                card.accessibilityLabel = entry.title
                card.isAccessibilityElement = true
                card.accessibilityTraits = .button
                card.tag = viewModel.notes.firstIndex(where: { $0.title == entry.title }) ?? 0
                return card
            }
            let row = horizontal(cards, spacing: 12)
            row.alignment = .fill
            row.distribution = .fillEqually
            gallery.addArrangedSubview(row)
        }
    }

    @objc private func openNote(_ gesture: UITapGestureRecognizer) {
        let note = viewModel.notes[gesture.view?.tag ?? 0]
        showInfo(title: note.emoji + " " + note.title, message: note.body)
    }

    private func updateProfileUI() {
        identifierLabel.text = "ID：\(viewModel.profile.identifier)"
        locationLabel.text = "IP属地：\(viewModel.profile.location)"
        nickname.text = viewModel.profile.nickname
        biographyLabel.text = viewModel.profile.biography
        avatar.configure(emoji: viewModel.profile.avatar, color: Palette.accent)
    }

    private func editProfile() {
        // SwiftUI 管理表单草稿，保存后由 UIKit 更新主页。
        let editor = EditProfileView(profile: viewModel.profile) { [weak self] profile in
            guard let self else { return }
            viewModel.updateProfile(profile)
        }
        let hostingController = UIHostingController(rootView: editor)
        hostingController.modalPresentationStyle = .pageSheet
        hostingController.sheetPresentationController?.detents = [.large()]
        present(hostingController, animated: true)
    }
}
