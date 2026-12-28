//
//  WaterLevelRouter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

final class WaterLevelRouter: RDRouter {

    typealias Presentation = WaterLevel.Presentation

    class RouterState: ObservableObject {
        @Published var presentation: Presentation?
    }

    weak var routerState: RouterState?
}

@MainActor
extension WaterLevelRouter: WaterLevelPresenter {

    func present(_ presentation: Presentation) async {
        routerState?.presentation = presentation
    }
}
