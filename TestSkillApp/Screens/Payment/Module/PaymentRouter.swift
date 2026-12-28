//
//  PaymentRouter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

final class PaymentRouter: RDRouter {

    class RouterState: ObservableObject {
        @Published var cardNumber = Payment.CardNumberModel()
    }

    weak var routerState: RouterState?
}

@MainActor
extension PaymentRouter: PaymentPresenter {}
