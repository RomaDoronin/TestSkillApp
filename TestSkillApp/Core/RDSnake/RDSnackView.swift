//
//  RDSnackView.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

/// Карточка снека: иконка, текст и необязательная кнопка справа
struct RDSnackView: View {

    let snack: RDSnack
    let action: RDSnackAction?
    let onAction: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                snack.icon
                    .frame(width: 20, height: 20)
                VStack(alignment: .leading, spacing: 0) {
                    Text(snack.title)
                        .font(.title)
                    if let subtitle = snack.subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                    }
                }
                .foregroundColor(.primary)
            }
            Spacer(minLength: 0)
            if let action {
                Button(action: onAction, label: { Text(action.title) })
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(snack.background, in: RoundedRectangle(cornerRadius: 16))
    }
}
