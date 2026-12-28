//
//  MapView.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

struct MapView: View {

    typealias Interactor = MapInteractor
    typealias RouterState = MapRouter.RouterState

    final class ViewState: RouterState {
        let interactor: MapInteractor

        init(interactor: MapInteractor) {
            self.interactor = interactor
        }
    }

    @ObservedObject var viewState: ViewState

    private var interactor: Interactor { viewState.interactor }

    var body: some View {
        VStack(spacing: 20) {
            Text("Map")

            Button("Уровень воды") {
                Task { await interactor.waterLevelButtonDidTap() }
            }

            Button("Push Checkout") {
                Task { await interactor.checkoutButtonDidTap() }
            }

            Button("Push Payment") {
                Task { await interactor.paymentButtonDidTap() }
            }
        }
        .onFirstAppear {
            Task { await interactor.viewDidFirstAppear() }
        }
    }
}

#if DEBUG

private struct Sample: View {

    var body: some View {
        Map.makePreview()
    }
}

#Preview {
    Sample()
}

#endif
