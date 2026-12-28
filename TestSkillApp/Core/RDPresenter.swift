//
//  RDPresenter.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 22.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Foundation

public protocol RDPresenter: Sendable {
    func presentDismiss() async
    func present(error: Error) async
    func present(snack: RDSnack) async
    /// Пересобрать пользовательский интерфейс начиная с текущего вида.
    func resetUI() async
    /// Системный щит "Поделиться"
    func present(share: [Sendable]) async
    func presentCopyToClipboard(text: String, message: String) async
}

public extension RDPresenter {

    func presentCopyToClipboard(text: String) async {
        await presentCopyToClipboard(text: text, message: "Скопировано")
    }
}

public extension RDPresenter {

    /// Удобная обёртка для всех вызовов async throws workers из logic-акторов.
    func catching(
        task: @Sendable () async throws -> Void
    ) async {
        do {
            try await task()
        } catch is CancellationError {
            print("Current Task cancelled")
        } catch let error as URLError {
            if error.code == .cancelled {
                print("Current URL Request cancelled")
            } else {
                await present(error: error)
            }
        } catch {
            await present(error: error)
        }
    }
}


