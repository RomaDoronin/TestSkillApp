//
//  PaymentInteractor.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import SwiftUI

protocol PaymentInteractor: Actor {
    func doneButtonDidTap() async
}

protocol PaymentPresenter: RDPresenter {}

actor PaymentLogic {

    private let presenter: PaymentPresenter
    private var isFinishing = false

    init(
        presenter: any PaymentPresenter,
        worker _: PaymentWorker
    ) {
        self.presenter = presenter
    }
}

// MARK: - PaymentInteractor

extension PaymentLogic: PaymentInteractor {

    func doneButtonDidTap() async {
        guard !isFinishing else { return }
        isFinishing = true
        await presenter.present(snack: .success("Всё хорошо!"))
        await presenter.presentDismiss()
    }
}
