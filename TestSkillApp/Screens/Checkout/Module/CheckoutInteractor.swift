//
//  CheckoutInteractor.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

protocol CheckoutInteractor: Actor {
    func viewDidFirstAppear() async
    func infoButtonDidTap() async
    func errorButtonDidTap() async
    func shareButtonDidTap() async
    func snakeSuccessButtonDidTap() async
    func snakeWarningButtonDidTap() async
    func copyToClipboardButtonDidTap(text: String) async
}

protocol CheckoutPresenter: RDPresenter {
    func present(_: Checkout.Presentation) async
    func presentInfo() async
}

actor CheckoutLogic {

    private let presenter: CheckoutPresenter
    private let worker: CheckoutWorker

    init(
        presenter: any CheckoutPresenter,
        worker: CheckoutWorker
    ) {
        self.presenter = presenter
        self.worker = worker
    }
}

// MARK: - CheckoutInteractor

extension CheckoutLogic: CheckoutInteractor {
    
    func viewDidFirstAppear() async {
        await fetchData()
    }

    func infoButtonDidTap() async {
        await presenter.presentInfo()
    }

    func errorButtonDidTap() async {
        let error: RDError = .test
        await presenter.present(error: error)
    }

    func shareButtonDidTap() async {
        let share = ["123456789"]
        await presenter.present(share: share)
    }

    func snakeSuccessButtonDidTap() async {
        await presenter.present(snack: .success("Все круто"))
    }

    func snakeWarningButtonDidTap() async {
        await presenter.present(snack: .warning("Беда", subtitle: "Все по новой"))
    }

    func copyToClipboardButtonDidTap(text: String) async {
        await presenter.presentCopyToClipboard(text: text)
    }
}

enum RDError: LocalizedError {
    case test

    var errorDescription: String? {
        switch self {
        case .test:
            "Тестовая ошибка"
        }
    }
}

private extension CheckoutLogic {

    func fetchData() async {
        // Загрузка данных

        // Передача загруженных данных на UI
        await presenter.present(Checkout.Presentation())
    }
}
