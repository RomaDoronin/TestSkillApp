//
//  RDSnack.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

@MainActor
public enum RDSnack: Hashable {
    // Добавочный UUID нужен чтобы rеdux механизм SwiftUI детектил изменение состояния UI после повторной отправки того же самого снека.
    // Первое значение — заголовок, `subtitle` — вторая строка обычным шрифтом: нет значения — нет и строки
    case error(String, subtitle: String? = nil, UUID = UUID())
    case warning(String, subtitle: String? = nil, UUID = UUID())
    case success(String, subtitle: String? = nil, UUID = UUID())
}

public extension View {
    /// Показать снек, когда значение сменилось. Можно вызвать на любом View
    func rdSnack(_ snack: RDSnack?) -> some View {
        onChange(of: snack) { _, snack in
            if let snack {
                RDSnackCenter.shared.show(snack)
            }
        }
    }
}

@MainActor
extension RDSnack {

    public var title: String {
        switch self {
        case let .error(title, _, _), let .warning(title, _, _), let .success(title, _, _): title
        }
    }

    public var subtitle: String? {
        switch self {
        case let .error(_, subtitle, _), let .warning(_, subtitle, _), let .success(_, subtitle, _): subtitle
        }
    }

    var background: Color {
        switch self {
        case .error: .red
        case .warning: .orange
        case .success: .green
        }
    }

    @ViewBuilder
    var icon: some View {
        switch self {
        case .error:
            Image(systemName: "xmark.circle.fill")
                .resizable()
        case .warning:
            Image(systemName: "exclamationmark.triangle.fill")
                .resizable()
        case .success:
            Image(systemName: "checkmark.circle.fill")
                .resizable()
        }
    }
}

#if DEBUG

private struct Sample: View {
    let router = RDRouter()

    var body: some View {
        VStack(spacing: 16) {
            Button("Error") {
                router.present(snack: .error("Error"))
            }
            Button("Warning") {
                router.present(snack: .warning("Warning\nDescription"))
            }
            Button("Success") {
                router.present(snack: .success("Товар добавлен в сравнение"))
            }
        }
        .rdRouting(with: router)
    }
}

#endif
