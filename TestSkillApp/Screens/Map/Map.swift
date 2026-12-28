//
//  Map.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

protocol MapWorker: Sendable {

}

@MainActor
struct Map {

    struct Configuration {
        let worker: MapWorker

        init(worker: MapWorker = MapProxy()) {
            self.worker = worker
        }
    }

    static func make(_ configuration: Configuration = .init()) -> some View {
        MapModule(configuration: configuration)
    }
}

private struct MapModule: View {

    @MainActor
    private final class ModuleState: ObservableObject {
        let router = MapRouter()
        let viewState: MapView.ViewState

        init(configuration: Map.Configuration) {
            self.viewState = .init(
                interactor: MapLogic(
                    presenter: router,
                    worker: configuration.worker
                )
            )
            router.routerState = viewState
        }
    }

    @StateObject private var state: ModuleState

    init(configuration: Map.Configuration) {
        _state = .init(wrappedValue: .init(configuration: configuration))
    }

    var body: some View {
        MapView(viewState: state.viewState)
            .rdRouting(with: state.router)
    }
}

#if DEBUG

extension Map {

    static func makePreview() -> some View {
        make()
    }
}

#endif
