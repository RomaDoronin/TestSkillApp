//
//  CheckoutRouter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

final class CheckoutRouter: RDRouter {

    typealias Presentation = Checkout.Presentation

    class RouterState: ObservableObject {
        @Published var presentation: Presentation?
    }

    weak var routerState: RouterState?
}

@MainActor
extension CheckoutRouter: CheckoutPresenter {
    
    func present(_ presentation: Presentation) async {
        // TODO: Настроить routerState

        routerState?.presentation = presentation
    }

    func presentInfo() async {
        fullScreenCover {
            Info.make()
        }
    }
}
