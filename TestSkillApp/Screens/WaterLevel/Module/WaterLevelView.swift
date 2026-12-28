//
//  WaterLevelView.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

struct WaterLevelView: View {

    typealias Interactor = WaterLevelInteractor
    typealias RouterState = WaterLevelRouter.RouterState

    final class ViewState: RouterState {
        let interactor: WaterLevelInteractor

        init(interactor: WaterLevelInteractor) {
            self.interactor = interactor
        }
    }

    @ObservedObject var viewState: ViewState

    private var interactor: Interactor { viewState.interactor }

    @State private var attempt = 0

    var body: some View {
        Group {
            switch viewState.presentation ?? .locating {
            case .locating:
                ProgressView("Определяем местоположение…")
            case .loading:
                ProgressView("Загружаем рельеф в радиусе 30 км…")
            case let .failed(message, settings):
                ContentUnavailableView {
                    Label("Карта недоступна", systemImage: "map")
                } description: {
                    Text(message)
                } actions: {
                    if settings, let url = URL(string: UIApplication.openSettingsURLString) {
                        Link("Открыть настройки", destination: url)
                    }
                    Button("Повторить") { attempt += 1 }
                        .buttonStyle(.borderedProminent)
                }
            case let .ready(model):
                WaterControls(model: model, interactor: interactor)
            }
        }
        .navigationTitle("Уровень воды")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: attempt) { await interactor.viewDidAppear() }
    }
}

private struct WaterControls: View {
    let model: WaterLevel.MapModel
    let interactor: WaterLevelInteractor
    @State private var level: Double?

    var body: some View {
        VStack(spacing: 0) {
            WaterMap(model: model)
            VStack(spacing: 10) {
                HStack {
                    Label("Над уровнем моря", systemImage: "water.waves")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(level ?? Double(model.level))) м")
                        .font(.title2.bold().monospacedDigit())
                        .contentTransition(.numericText())
                }
                if model.range.lowerBound == model.range.upperBound {
                    Text("После исключения крайних 10 % с каждой стороны осталась одна высота.")
                } else {
                    Slider(value: Binding(
                        get: { level ?? Double(model.level) },
                        set: { level = $0 }
                    ), in: model.range, step: 1) {
                        Text("Уровень воды")
                    } minimumValueLabel: {
                        Text("\(Int(model.range.lowerBound))")
                    } maximumValueLabel: {
                        Text("\(Int(model.range.upperBound))")
                    }
                    .font(.caption)
                    .accessibilityValue("\(Int(level ?? Double(model.level))) метров")
                }
                Text("Синим показаны участки не выше выбранного уровня в радиусе 30 км. Преграды и течение не учитываются.")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Link("Источники высот · Mapzen", destination: URL(string: "https://github.com/tilezen/joerd/blob/master/docs/attribution.md")!)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.caption)
            .padding()
        }
        .task(id: level) {
            if let level {
                await interactor.sliderDidChange(level: Int(level))
            }
        }
    }
}
