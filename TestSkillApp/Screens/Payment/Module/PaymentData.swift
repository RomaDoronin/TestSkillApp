//
//  PaymentData.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

extension Payment {
    struct CardNumberModel {
        var groups = Array(repeating: [0, 0, 0, 0], count: 4)

        func text(for group: Int) -> String {
            groups[group].map(String.init).joined()
        }
    }
}
