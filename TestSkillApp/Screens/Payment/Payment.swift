//
//  Payment.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

protocol PaymentWorker: Sendable {

}

@MainActor
struct Payment {

    struct Configuration {
        let worker: PaymentWorker

        init(worker: PaymentWorker = PaymentProxy()) {
            self.worker = worker
        }
    }

    static func make(_ configuration: Configuration = .init()) -> some View {
        PaymentModule(configuration: configuration)
    }
}

private struct PaymentModule: View {

    @MainActor
    private final class ModuleState: ObservableObject {
        let router = PaymentRouter()
        let viewState: PaymentView.ViewState

        init(configuration: Payment.Configuration) {
            self.viewState = .init(
                interactor: PaymentLogic(
                    presenter: router,
                    worker: configuration.worker
                )
            )
            router.routerState = viewState
        }
    }

    @StateObject private var state: ModuleState

    init(configuration: Payment.Configuration) {
        _state = .init(wrappedValue: .init(configuration: configuration))
    }

    var body: some View {
        PaymentView(viewState: state.viewState)
            .rdRouting(with: state.router)
    }
}

#if DEBUG

extension Payment {

    static func makePreview() -> some View {
        make()
    }
}

#endif
