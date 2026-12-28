//
//  InfoInteractor.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Foundation

protocol InfoInteractor: Actor {
    func viewDidFirstAppear() async
    func retryButtonDidTap() async
    func backButtonDidTap() async
}

protocol InfoPresenter: RDPresenter {
    func present(_: Info.Presentation) async
}

actor InfoLogic {

    private let presenter: InfoPresenter
    private let worker: InfoWorker

    init(
        presenter: any InfoPresenter,
        worker: InfoWorker
    ) {
        self.presenter = presenter
        self.worker = worker
    }
}

// MARK: - InfoInteractor

extension InfoLogic: InfoInteractor {
    
    func viewDidFirstAppear() async {
        await fetchData()
    }

    func retryButtonDidTap() async {
        await fetchData()
    }

    func backButtonDidTap() async {
        await presenter.presentDismiss()
    }
}

private extension InfoLogic {

    func fetchData() async {
        await presenter.present(.loading)
        do {
            let rates = try await worker.fetchRates()
            try Task.checkCancellation()
            await presenter.present(.loaded(makeModel(from: rates)))
        } catch {
            guard !Task.isCancelled else { return }
            await presenter.present(.failed)
        }
    }

    func makeModel(from rates: Info.RatesDomain) -> Info.RatesModel {
        func row(_ title: String, _ rate: Info.RateDomain, precision: Int) -> Info.RateModel {
            let text = rate.value.formatted(.currency(code: "RUB")
                .precision(.fractionLength(precision))
                .locale(Locale(identifier: "ru_RU")))
            return Info.RateModel(title: title, subtitle: rate.date, text: text)
        }

        return Info.RatesModel(
            metals: [
                row("Золото, 1 г", rates.gold, precision: 2),
                row("Серебро, 1 г", rates.silver, precision: 2)
            ],
            currencies: [
                row("1 доллар США", rates.dollar, precision: 4),
                row("1 евро", rates.euro, precision: 4)
            ]
        )
    }
}
