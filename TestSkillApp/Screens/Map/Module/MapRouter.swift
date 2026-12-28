//
//  MapRouter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

final class MapRouter: RDRouter {

    typealias Presentation = Map.Presentation

    class RouterState: ObservableObject {
        @Published var presentation: Presentation?
    }

    weak var routerState: RouterState?
}

@MainActor
extension MapRouter: MapPresenter {
    
    func present(_ presentation: Presentation) async {
        // TODO: Настроить routerState

        routerState?.presentation = presentation
    }

    func presentCheckout() async {
        push {
            Checkout.make()
        }
    }

    func presentPayment() async {
        push {
            Payment.make()
        }
    }

    func presentWaterLevel() async {
        push {
            WaterLevel.make()
        }
    }
}
