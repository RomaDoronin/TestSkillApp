//
//  RDSnackCenter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI
import UIKit
import Combine

/// Кнопка в снеке. После нажатия снек закрывается
public struct RDSnackAction: Hashable, Sendable {

    public let title: String
    let handler: @MainActor @Sendable () -> Void
    private let id = UUID()

    public init(title: String, handler: @escaping @MainActor @Sendable () -> Void) {
        self.title = title
        self.handler = handler
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

/// Снек в очереди вместе с кнопкой
@MainActor
struct RDSnackItem: Hashable {
    let id = UUID()
    let snack: RDSnack
    let action: RDSnackAction?
}

/// Снеки всего приложения: своё окно поверх экранов, очередь, таймер на каждый снек.
/// Роутеры шлют сюда через `present(snack:)`
@MainActor
public final class RDSnackCenter: ObservableObject {

    public static let shared = RDSnackCenter()

    private enum Metrics {
        static let lifetime: UInt64 = 3_000_000_000
        /// Сколько снек ещё виден, если его потянули и отпустили
        static let lifetimeAfterDrag: UInt64 = 1_500_000_000
        /// Дольше анимации ухода, иначе окно спрячется раньше, чем снек уедет
        static let hideWindowDelay: UInt64 = 600_000_000
        /// Новый снек выезжает, когда прошлый почти ушёл
        static let replaceDelay: UInt64 = 400_000_000
    }

    @Published private(set) var snacks: [RDSnackItem] = []
    /// Верх области снеков в координатах окна: под навбаром верхнего экрана
    @Published private(set) var topInset: CGFloat = 0

    /// Где сейчас снеки: касания мимо уходят в приложение
    var touchArea: CGRect = .zero

    private var window: RDSnackWindow?
    private var timers: [RDSnackItem: Task<Void, Never>] = [:]
    /// Ждёт, пока уйдёт прошлый снек. Пришло несколько — покажем последний
    private var replacement: RDSnackItem?
    private var replacementTask: Task<Void, Never>?

    private static let appearAnimation = Animation.spring(response: 0.5, dampingFraction: 0.9)
    private static func disappearAnimation(initialVelocity: CGFloat = 0) -> Animation {
        .interpolatingSpring(stiffness: 195, damping: 28, initialVelocity: initialVelocity)
    }

    private init() {}

    /// - Parameter replacesCurrent: снек на экране один — новый выезжает, когда уедет прошлый.
    ///   Без него снеки встают друг под другом
    public func show(_ snack: RDSnack, action: RDSnackAction? = nil, replacesCurrent: Bool = false) {
        let snack = RDSnackItem(snack: snack, action: action)

        if replacesCurrent, !snacks.isEmpty {
            replace(with: snack)
        } else if replacesCurrent, replacementTask != nil {
            replacement = snack
        } else {
            present(snack)
        }
    }

    /// - Parameter initialVelocity: скорость смаха: снек продолжает движение пальца, а не стартует с нуля
    func dismiss(_ snack: RDSnackItem, initialVelocity: CGFloat = 0) {
        timers[snack]?.cancel()
        timers[snack] = nil
        withAnimation(Self.disappearAnimation(initialVelocity: initialVelocity)) {
            snacks.removeAll { $0 == snack }
        }
        hideWindowWhenEmpty()
    }

    /// Пока снек держат пальцем, он не уходит
    func dragStarted(_ snack: RDSnackItem) {
        timers[snack]?.cancel()
        timers[snack] = nil
    }

    func dragCancelled(_ snack: RDSnackItem) {
        scheduleDismiss(snack, after: Metrics.lifetimeAfterDrag)
    }
}

private extension RDSnackCenter {

    func present(_ snack: RDSnackItem) {
        guard let window = windowIfNeeded() else { return }

        // В стопке не двигаем уже показанные
        if snacks.isEmpty {
            topInset = RDSnackPlacement.contentTop(below: window)
        }

        if window.isHidden {
            window.isHidden = false
            window.rootViewController?.view.layoutIfNeeded()
        }
        append(snack)
    }

    func replace(with snack: RDSnackItem) {
        replacement = snack
        for current in snacks {
            timers[current]?.cancel()
            timers[current] = nil
        }
        withAnimation(Self.disappearAnimation()) {
            snacks.removeAll()
        }

        replacementTask?.cancel()
        replacementTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: Metrics.replaceDelay)
            guard let self, !Task.isCancelled else { return }
            replacementTask = nil
            if let next = replacement {
                replacement = nil
                present(next)
            }
        }
    }

    func append(_ snack: RDSnackItem) {
        withAnimation(Self.appearAnimation) {
            snacks.append(snack)
        }
        scheduleDismiss(snack, after: Metrics.lifetime)
    }

    func scheduleDismiss(_ snack: RDSnackItem, after delay: UInt64) {
        timers[snack]?.cancel()
        timers[snack] = Task { [weak self] in
            try? await Task.sleep(nanoseconds: delay)
            guard !Task.isCancelled else { return }
            self?.dismiss(snack)
        }
    }

    /// Пустое окно прячем: иначе оно влияет на статус-бар
    func hideWindowWhenEmpty() {
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: Metrics.hideWindowDelay)
            guard let self, snacks.isEmpty else { return }
            window?.isHidden = true
        }
    }

    func windowIfNeeded() -> RDSnackWindow? {
        if let window, window.windowScene?.activationState == .foregroundActive {
            return window
        }
        window?.isHidden = true
        window = nil

        guard
            let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })
        else {
            return nil
        }

        let window = RDSnackWindow(windowScene: scene, center: self)
        self.window = window
        return window
    }
}

/// Окно снеков. Ловит касания только по снекам, остальное — экрану под ним
@MainActor
final class RDSnackWindow: UIWindow {

    private unowned let snackCenter: RDSnackCenter

    init(windowScene: UIWindowScene, center: RDSnackCenter) {
        self.snackCenter = center
        super.init(windowScene: windowScene)

        windowLevel = .statusBar - 1
        backgroundColor = .clear

        let host = UIHostingController(rootView: RDSnackOverlay(center: center))
        host.view.backgroundColor = .clear
        rootViewController = host
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard snackCenter.touchArea.contains(point) else { return nil }
        return super.hitTest(point, with: event)
    }
}

/// Где ставить снек: под видимым навбаром верхнего экрана, без навбара — под safe area
@MainActor
enum RDSnackPlacement {

    static func contentTop(below snackWindow: UIWindow) -> CGFloat {
        guard
            let window = snackWindow.windowScene?.windows.first(where: { $0.windowLevel == .normal && !$0.isHidden }),
            var top = window.rootViewController
        else {
            return snackWindow.safeAreaInsets.top
        }

        while let presented = top.presentedViewController, !presented.isBeingDismissed {
            top = presented
        }

        let screenTop = top.view.convert(top.view.bounds, to: window).minY
        let safeTop = screenTop + top.view.safeAreaInsets.top
        let navigationBottom = visibleNavigationBars(in: top.view)
            .map { $0.convert($0.bounds, to: window) }
            // Только бары у верха экрана, а не встроенные ниже
            .filter { $0.minY <= safeTop + 1 }
            .map(\.maxY)
            .max()

        return navigationBottom ?? safeTop
    }

    private static func visibleNavigationBars(in view: UIView) -> [UINavigationBar] {
        guard isVisible(view) else { return [] }
        if let bar = view as? UINavigationBar { return [bar] }
        return view.subviews.flatMap(visibleNavigationBars(in:))
    }

    private static func isVisible(_ view: UIView) -> Bool {
        !view.isHidden && view.alpha > 0.01 && view.window != nil
    }
}

/// Список снеков у верхнего края окна
struct RDSnackOverlay: View {

    @ObservedObject var center: RDSnackCenter

    var body: some View {
        VStack(spacing: 0) {
            ForEach(center.snacks, id: \.self) { snack in
                RDSnackRow(snack: snack, center: center)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background {
            GeometryReader { proxy in
                let frame = proxy.frame(in: .global)
                Color.clear
                    .onAppear { center.touchArea = frame }
                    .onChange(of: frame) { center.touchArea = $1 }
            }
        }
        .padding(.top, center.topInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
    }
}

/// Снек закрывается тапом или свайпом вверх
struct RDSnackRow: View {

    private enum Metrics {
        static let dismissDistance: CGFloat = 20
        static let dismissVelocity: CGFloat = 60
        /// Вниз тянется туго: закрывается только вверх
        static let downResistance: CGFloat = 4
        static let maxFlickVelocity: CGFloat = 14
    }

    let snack: RDSnackItem
    let center: RDSnackCenter

    @State private var dragOffset: CGFloat = 0
    @State private var isDragging = false
    @State private var height: CGFloat = 0

    var body: some View {
        RDSnackView(snack: snack.snack, action: snack.action, onAction: performAction)
            .fixedSize(horizontal: false, vertical: true)
            .padding(EdgeInsets(top: 8, leading: 12, bottom: 0, trailing: 12))
            .background {
                GeometryReader { proxy in
                    Color.clear
                        .onAppear { height = proxy.size.height }
                        .onChange(of: proxy.size.height) { height = $1 }
                }
            }
            .offset(y: dragOffset < 0 ? dragOffset : dragOffset / Metrics.downResistance)
            // Свайп приоритетнее кнопки: иначе снек не смахнуть, если начать с неё.
            // Тап по кнопке не ломается: свайп включается только после сдвига на 5 pt
            .highPriorityGesture(
                DragGesture(minimumDistance: 5)
                    .onChanged { value in
                        if !isDragging {
                            isDragging = true
                            center.dragStarted(snack)
                        }
                        dragOffset = value.translation.height
                    }
                    .onEnded { value in
                        isDragging = false
                        let isDismissed = value.translation.height < -Metrics.dismissDistance
                            || value.predictedEndTranslation.height < -Metrics.dismissVelocity
                        if isDismissed {
                            center.dismiss(snack, initialVelocity: flickVelocity(value))
                        } else {
                            center.dragCancelled(snack)
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { dragOffset = 0 }
                        }
                    }
            )
            .onTapGesture { center.dismiss(snack) }
    }

    /// Скорость вверх в долях пути снека. `velocity` у жеста есть только с iOS 17, поэтому считаем по инерции
    private func flickVelocity(_ value: DragGesture.Value) -> CGFloat {
        guard height > 0 else { return 0 }
        let inertia = value.translation.height - value.predictedEndTranslation.height
        return min(max(inertia, 0) * 4 / height, Metrics.maxFlickVelocity)
    }

    private func performAction() {
        snack.action?.handler()
        center.dismiss(snack)
    }
}
