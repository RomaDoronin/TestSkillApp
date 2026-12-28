//
//  MapInteractor.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

protocol MapInteractor: Actor {
    func viewDidFirstAppear() async
    func checkoutButtonDidTap() async
    func paymentButtonDidTap() async
    func waterLevelButtonDidTap() async
}

protocol MapPresenter: RDPresenter {
    func present(_: Map.Presentation) async
    func presentCheckout() async
    func presentPayment() async
    func presentWaterLevel() async
}

actor MapLogic {

    private let presenter: MapPresenter
    private let worker: MapWorker

    init(
        presenter: any MapPresenter,
        worker: MapWorker
    ) {
        self.presenter = presenter
        self.worker = worker
    }
}

// MARK: - MapInteractor

extension MapLogic: MapInteractor {
    
    func viewDidFirstAppear() async {
        await fetchData()
    }

    func checkoutButtonDidTap() async {
        await presenter.presentCheckout()
    }

    func waterLevelButtonDidTap() async {
        await presenter.presentWaterLevel()
    }

    func paymentButtonDidTap() async {
        await presenter.presentPayment()
    }
}

private extension MapLogic {

    func fetchData() async {
        // Загрузка данных

        // Передача загруженных данных на UI
        await presenter.present(Map.Presentation())
    }
}
