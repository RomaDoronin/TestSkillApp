//
//  RDRouter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

@MainActor
open class RDRouter: ObservableObject {
    @Published fileprivate var path: [Destination] = []
    @Published fileprivate var modal: Modal?
    @Published fileprivate var contentID = UUID()
    @Published fileprivate var errorMessage: String?
    fileprivate weak var parentStack: RDRouter?
    fileprivate var entryID: UUID?
    fileprivate var dismiss: DismissAction?

    private var stack: RDRouter { parentStack ?? self }
    private var pendingModal: Modal?
    private var isDismissing = false
    private var closeAfterDismiss = false
    private var appearedModalID: UUID?

    /// Снеки экрана заменяют друг друга, а не встают стопкой
    open var replacesCurrentSnack: Bool { false }

    func presentDismiss() {
        dismissSelf()
    }

    public func resetUI() {
        contentID = UUID()
    }

    func present(error: Error) async {
        let reason = (error as? LocalizedError)?.failureReason
        present(snack: .error(error.localizedDescription, subtitle: reason))
    }

    func present(share: [Sendable]) async {
        bottomSheet {
            UIViewControllerWrapper(
                viewController: UIActivityViewController(
                    activityItems: share,
                    applicationActivities: nil
                )
            )
        }
    }

    public func bottomSheet<V: View>(@ViewBuilder view: () -> V) {
        sheet(view: view)
    }

    /// Снек с кнопкой, например «Сравнить»
    public func present(snack: RDSnack, action: RDSnackAction) {
        RDSnackCenter.shared.show(snack, action: action, replacesCurrent: replacesCurrentSnack)
    }

    func push<V: View>(@ViewBuilder view: () -> V) {
        // Только верхний экран может добавить следующий, в том числе при двойном тапе.
        guard stack.path.last?.id == entryID, modal == nil, !isDismissing else { return }
        stack.path.append(Destination(view: AnyView(view())))
    }

    public func presentCopyToClipboard(text: String, message: String) async {
        let pasteBoard = UIPasteboard.general
        pasteBoard.string = text
        present(snack: .success(message))
    }

    /// Закрывает верхний модальный экран или возвращается на один шаг.
    func dismissChild() {
        pendingModal = nil
        if modal != nil {
            dismissModal()
        } else if !isDismissing, stack.path.last?.id != entryID,
                  entryID == nil || stack.path.contains(where: { $0.id == entryID }) {
            stack.path.removeLast()
        }
    }

    func dismissSelf() {
        pendingModal = nil
        if modal != nil || isDismissing {
            closeAfterDismiss = true
            dismissModal()
        } else if let entryID {
            guard let index = stack.path.firstIndex(where: { $0.id == entryID }) else { return }
            stack.path.removeSubrange(index...)
        } else if let dismiss {
            dismiss()
        } else {
            path.removeAll()
        }
    }

    func sheet<V: View>(@ViewBuilder view: () -> V) {
        show(Modal(view: AnyView(view()), fullScreen: false))
    }

    func fullScreenCover<V: View>(@ViewBuilder view: () -> V) {
        show(Modal(view: AnyView(view()), fullScreen: true))
    }

    private func show(_ next: Modal) {
        guard !closeAfterDismiss else { return }
        if modal == nil && !isDismissing {
            modal = next
        } else {
            pendingModal = next
            dismissModal()
        }
    }

    // До появления экрана SwiftUI может пропустить onDismiss.
    fileprivate func dismissModal() {
        guard let modal else { return }
        isDismissing = true
        if appearedModalID == modal.id { self.modal = nil }
    }

    fileprivate func modalAppeared(_ id: UUID) {
        guard modal?.id == id else { return }
        appearedModalID = id
        if isDismissing { dismissModal() }
    }

    fileprivate func modalDismissed() {
        appearedModalID = nil
        isDismissing = false
        modal = pendingModal
        pendingModal = nil
        if closeAfterDismiss {
            closeAfterDismiss = false
            dismissSelf()
        }
    }

    func present(snack: RDSnack) {
        RDSnackCenter.shared.show(snack, replacesCurrent: replacesCurrentSnack)
    }
}

fileprivate extension RDRouter {

    struct Modal: Identifiable {
        let id = UUID()
        let view: AnyView
        let fullScreen: Bool
    }

    struct Destination: Identifiable, Hashable {
        let id = UUID()
        let view: AnyView

        nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.id == rhs.id
        }

        nonisolated func hash(into hasher: inout Hasher) {
            hasher.combine(id)
        }
    }
}

private struct RDStackEntry {
    let owner: RDRouter
    let id: UUID
}

private extension EnvironmentValues {
    @Entry var rdStackEntry: RDStackEntry? = nil
}

private struct RDRoutingModifier: ViewModifier {
    @ObservedObject var router: RDRouter
    @Environment(\.rdStackEntry) private var entry
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isPresented) private var isPresented

    func body(content: Content) -> some View {
        Group {
            if entry != nil {
                content.id(router.contentID)
            } else {
                NavigationStack(path: $router.path) {
                    content.id(router.contentID)
                        .navigationDestination(for: RDRouter.Destination.self) { destination in
                            destination.view.environment(\.rdStackEntry, RDStackEntry(owner: router, id: destination.id))
                        }
                }
            }
        }
        .sheet(item: binding(fullScreen: false), onDismiss: router.modalDismissed) { modalView($0) }
        .fullScreenCover(item: binding(fullScreen: true), onDismiss: router.modalDismissed) { modalView($0) }
        .alert("Ошибка", isPresented: Binding(
            get: { router.errorMessage != nil },
            set: { if !$0 { router.errorMessage = nil } }
        )) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text(router.errorMessage ?? "")
        }
        .onAppear {
            router.parentStack = entry?.owner
            router.entryID = entry?.id
            router.dismiss = isPresented && entry == nil ? dismiss : nil
        }
    }

    private func binding(fullScreen: Bool) -> Binding<RDRouter.Modal?> {
        Binding(
            get: { router.modal?.fullScreen == fullScreen ? router.modal : nil },
            set: { if $0 == nil, router.modal?.fullScreen == fullScreen { router.dismissModal() } }
        )
    }

    private func modalView(_ modal: RDRouter.Modal) -> some View {
        modal.view
            .environment(\.rdStackEntry, nil)
            .onAppear { router.modalAppeared(modal.id) }
    }
}

extension View {
    func rdRouting(with router: RDRouter) -> some View {
        modifier(RDRoutingModifier(router: router))
    }
}
