//
//  Info.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

protocol InfoWorker: Sendable {
    func fetchRates() async throws -> Info.RatesDomain
}

@MainActor
struct Info {

    struct Configuration {
        let worker: InfoWorker

        init(worker: InfoWorker = InfoProxy()) {
            self.worker = worker
        }
    }

    static func make(_ configuration: Configuration = .init()) -> some View {
        InfoModule(configuration: configuration)
    }
}

private struct InfoModule: View {

    @MainActor
    private final class ModuleState: ObservableObject {
        let router = InfoRouter()
        let viewState: InfoView.ViewState

        init(configuration: Info.Configuration) {
            self.viewState = .init(
                interactor: InfoLogic(
                    presenter: router,
                    worker: configuration.worker
                )
            )
            router.routerState = viewState
        }
    }

    @StateObject private var state: ModuleState

    init(configuration: Info.Configuration) {
        _state = .init(wrappedValue: .init(configuration: configuration))
    }

    var body: some View {
        InfoView(viewState: state.viewState)
            .rdRouting(with: state.router)
    }
}

#if DEBUG

extension Info {

    static func makePreview() -> some View {
        make()
    }
}

#endif
