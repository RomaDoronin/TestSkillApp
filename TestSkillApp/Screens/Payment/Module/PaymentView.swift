//
//  PaymentView.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

struct PaymentView: View {

    typealias Interactor = PaymentInteractor
    typealias RouterState = PaymentRouter.RouterState

    final class ViewState: RouterState {
        let interactor: PaymentInteractor

        init(interactor: PaymentInteractor) {
            self.interactor = interactor
        }
    }

    @ObservedObject var viewState: ViewState

    private var interactor: Interactor { viewState.interactor }

    @State private var selectedGroup = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                card

                Text("Выберите группу цифр на карте и прокрутите колёсики.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                HStack(spacing: 8) {
                    ForEach(0..<4) { index in
                        digitWheel(group: selectedGroup, index: index)
                    }
                }
                .id(selectedGroup)
            }
            .padding(20)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Payment")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                Task { await interactor.doneButtonDidTap() }
            } label: {
                Text("Готово")
                    .font(.headline)
                    .frame(maxWidth: 440)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
            .background(.bar)
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 40) {
            Label("Номер карты", systemImage: "creditcard")
                .font(.headline)

            HStack(spacing: 6) {
                ForEach(viewState.cardNumber.groups.indices, id: \.self) { group in
                    let selected = selectedGroup == group
                    Button {
                        selectedGroup = group
                    } label: {
                        Text(viewState.cardNumber.text(for: group))
                            .font(.system(.title2, design: .monospaced).weight(.medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .padding(.horizontal, 4)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .foregroundStyle(selected ? Color.indigo : .white)
                            .background(.white.opacity(selected ? 1 : 0.12), in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Группа \\(group + 1)")
                    .accessibilityValue(viewState.cardNumber.text(for: group))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
        .padding(16)
        .padding(.vertical, 12)
        .foregroundStyle(.white)
        .background(
            LinearGradient(colors: [.indigo, .black], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .privacySensitive()
    }

    private func digitWheel(group: Int, index: Int) -> some View {
        Picker("Цифра \\(group * 4 + index + 1)", selection: $viewState.cardNumber.groups[group][index]) {
            ForEach(0..<10) { digit in
                Text(String(digit))
                    .font(.title.monospacedDigit())
                    .tag(digit)
            }
        }
        .pickerStyle(.wheel)
        .frame(maxWidth: .infinity)
        .frame(height: 160)
        .clipped()
        .contentShape(Rectangle())
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}

#if DEBUG

private struct Sample: View {

    var body: some View {
        Payment.makePreview()
    }
}

#Preview {
    Sample()
}

#endif
