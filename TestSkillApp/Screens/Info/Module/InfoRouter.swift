//
//  InfoRouter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Combine
import SwiftUI

final class InfoRouter: RDRouter {

    typealias Presentation = Info.Presentation

    class RouterState: ObservableObject {
        @Published var presentation: Presentation = .loading
    }

    weak var routerState: RouterState?
}

@MainActor
extension InfoRouter: InfoPresenter {
    
    func present(_ presentation: Presentation) async {
        routerState?.presentation = presentation
    }
}
