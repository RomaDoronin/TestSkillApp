//
//  CheckoutView.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

struct CheckoutView: View {

    typealias Interactor = CheckoutInteractor
    typealias RouterState = CheckoutRouter.RouterState

    final class ViewState: RouterState {
        let interactor: CheckoutInteractor

        init(interactor: CheckoutInteractor) {
            self.interactor = interactor
        }
    }

    @State private var textToCopy = ""
    @FocusState private var isEditing: Bool

    @ObservedObject var viewState: ViewState

    private var interactor: Interactor { viewState.interactor }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ratesButton
                notifications
                clipboard
            }
            .padding(20)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Поделиться номером", systemImage: "square.and.arrow.up") {
                    Task { await interactor.shareButtonDidTap() }
                }
            }
        }
        .onFirstAppear {
            Task { await interactor.viewDidFirstAppear() }
        }
    }

    private var ratesButton: some View {
        Button {
            Task { await interactor.infoButtonDidTap() }
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title2)
                        .padding(.bottom, 10)
                    Text("Курсы к рублю")
                        .font(.title2.bold())
                    Text("Валюты и драгоценные металлы")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right")
                    .font(.headline)
                    .padding(12)
                    .background(.white.opacity(0.16), in: Circle())
            }
            .multilineTextAlignment(.leading)
            .padding(20)
            .foregroundStyle(.white)
            .background(
                LinearGradient(colors: [.indigo, .black], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 22)
            )
        }
        .buttonStyle(.plain)
    }

    private var notifications: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Проверка уведомлений")
                .font(.headline)
            VStack(spacing: 0) {
                notificationButton("Успех", icon: "checkmark.circle.fill", color: .green) {
                    await interactor.snakeSuccessButtonDidTap()
                }
                Divider().padding(.leading, 60)
                notificationButton("Предупреждение", icon: "exclamationmark.triangle.fill", color: .orange) {
                    await interactor.snakeWarningButtonDidTap()
                }
                Divider().padding(.leading, 60)
                notificationButton("Ошибка", icon: "xmark.octagon.fill", color: .red) {
                    await interactor.errorButtonDidTap()
                }
            }
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        }
    }

    private func notificationButton(
        _ title: String,
        icon: String,
        color: Color,
        action: @escaping @MainActor () async -> Void
    ) -> some View {
        Button {
            isEditing = false
            Task { await action() }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityHidden(true)
                Text(title)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Показать уведомление «\(title)»")
    }

    private var clipboard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Буфер обмена")
                .font(.headline)
            TextField("Введите текст", text: $textToCopy, axis: .vertical)
                .lineLimit(1...4)
                .focused($isEditing)
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

            Button {
                isEditing = false
                Task { await interactor.copyToClipboardButtonDidTap(text: textToCopy) }
            } label: {
                Label("Скопировать", systemImage: "doc.on.doc")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(.indigo)
            .disabled(textToCopy.isEmpty)
        }
    }
}

#if DEBUG

private struct Sample: View {

    var body: some View {
        Checkout.makePreview()
    }
}

#Preview {
    Sample()
}

#endif
