//
//  InfoView.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

struct InfoView: View {

    typealias Interactor = InfoInteractor
    typealias RouterState = InfoRouter.RouterState

    final class ViewState: RouterState {
        let interactor: InfoInteractor

        init(interactor: InfoInteractor) {
            self.interactor = interactor
        }
    }

    @ObservedObject var viewState: ViewState

    private var interactor: Interactor { viewState.interactor }

    var body: some View {
        NavigationStack {
            Group {
                switch viewState.presentation {
                case .loading:
                    ProgressView("Загрузка курсов…")
                case .loaded(let rates):
                    List {
                        Section("Драгоценные металлы") {
                            ForEach(rates.metals, id: \.title, content: row)
                        }
                        Section {
                            ForEach(rates.currencies, id: \.title, content: row)
                        } header: {
                            Text("Валюты")
                        } footer: {
                            Text("По данным Банка России")
                        }
                    }
                case .failed:
                    ContentUnavailableView {
                        Label("Не удалось загрузить курсы", systemImage: "exclamationmark.triangle")
                    } actions: {
                        Button("Повторить") {
                            Task { await interactor.retryButtonDidTap() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Курсы к рублю")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Назад") {
                        Task { await interactor.backButtonDidTap() }
                    }
                }
            }
        }
        .task { await interactor.viewDidFirstAppear() }
    }

    private func row(_ model: Info.RateModel) -> some View {
        LabeledContent {
            Text(model.text)
                .monospacedDigit()
                .foregroundStyle(.primary)
        } label: {
            Text(model.title)
            Text(model.subtitle)
        }
    }
}

#if DEBUG

private struct Sample: View {

    var body: some View {
        Info.makePreview()
    }
}

#Preview {
    Sample()
}

#endif
