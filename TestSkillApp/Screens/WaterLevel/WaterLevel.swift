//
//  WaterLevel.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import CoreLocation
import SwiftUI

protocol WaterLevelWorker: Sendable {
    func location() async throws -> CLLocationCoordinate2D
    func terrain(at center: CLLocationCoordinate2D) async throws -> TerrainDomain
}

@MainActor
struct WaterLevel {

    struct Configuration {
        let worker: WaterLevelWorker

        init(worker: WaterLevelWorker = WaterLevelProxy()) {
            self.worker = worker
        }
    }

    static func make(_ configuration: Configuration = .init()) -> some View {
        WaterLevelModule(configuration: configuration)
    }
}

private struct WaterLevelModule: View {

    @MainActor
    private final class ModuleState: ObservableObject {
        let router = WaterLevelRouter()
        let viewState: WaterLevelView.ViewState

        init(configuration: WaterLevel.Configuration) {
            self.viewState = .init(
                interactor: WaterLevelLogic(
                    presenter: router,
                    worker: configuration.worker
                )
            )
            router.routerState = viewState
        }
    }

    @StateObject private var state: ModuleState

    init(configuration: WaterLevel.Configuration) {
        _state = .init(wrappedValue: .init(configuration: configuration))
    }

    var body: some View {
        WaterLevelView(viewState: state.viewState)
            .rdRouting(with: state.router)
    }
}

#if DEBUG

extension WaterLevel {

    static func makePreview() -> some View {
        make()
    }
}

#endif
