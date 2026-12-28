//
//  Checkout.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

protocol CheckoutWorker: Sendable {

}

@MainActor
struct Checkout {

    struct Configuration {
        let worker: CheckoutWorker

        init(worker: CheckoutWorker = CheckoutProxy()) {
            self.worker = worker
        }
    }

    static func make(_ configuration: Configuration = .init()) -> some View {
        CheckoutModule(configuration: configuration)
    }
}

private struct CheckoutModule: View {

    @MainActor
    private final class ModuleState: ObservableObject {
        let router = CheckoutRouter()
        let viewState: CheckoutView.ViewState

        init(configuration: Checkout.Configuration) {
            self.viewState = .init(
                interactor: CheckoutLogic(
                    presenter: router,
                    worker: configuration.worker
                )
            )
            router.routerState = viewState
        }
    }

    @StateObject private var state: ModuleState

    init(configuration: Checkout.Configuration) {
        _state = .init(wrappedValue: .init(configuration: configuration))
    }

    var body: some View {
        CheckoutView(viewState: state.viewState)
            .rdRouting(with: state.router)
    }
}

#if DEBUG

extension Checkout {

    static func makePreview() -> some View {
        make()
    }
}

#endif
