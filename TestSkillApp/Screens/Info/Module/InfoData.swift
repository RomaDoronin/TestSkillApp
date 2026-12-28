//
//  InfoData.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Foundation

extension Info {
    nonisolated struct RateDomain: Sendable {
        let value: Decimal
        let date: String
    }

    nonisolated struct RatesDomain: Sendable {
        let gold: RateDomain
        let silver: RateDomain
        let dollar: RateDomain
        let euro: RateDomain
    }

    nonisolated struct RateModel: Sendable {
        let title: String
        let subtitle: String
        let text: String
    }

    nonisolated struct RatesModel: Sendable {
        let metals: [RateModel]
        let currencies: [RateModel]
    }

    nonisolated enum Presentation: Sendable {
        case loading
        case loaded(RatesModel)
        case failed
    }
}
