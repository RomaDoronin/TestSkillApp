//
//  InfoProxy.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Foundation

actor InfoProxy: InfoWorker {
    private let ratesService: any RatesService

    init(ratesService: any RatesService = CBRRatesService()) {
        self.ratesService = ratesService
    }

    func fetchRates() async throws -> Info.RatesDomain {
        let (currencies, metals) = try await ratesService.fetchRates()

        func currency(_ code: String) throws -> Info.RateDomain {
            guard let item = currencies.valutes.first(where: { $0.charCode == code }) else {
                throw URLError(.cannotParseResponse)
            }
            return try rate(item.vunitRate, date: currencies.date)
        }

        func metal(_ code: String) throws -> Info.RateDomain {
            // ЦБ возвращает котировки в хронологическом порядке.
            guard let item = metals.records.last(where: { $0.code == code }) else {
                throw URLError(.cannotParseResponse)
            }
            return try rate(item.buy, date: item.date)
        }

        return try Info.RatesDomain(
            gold: metal("1"),
            silver: metal("2"),
            dollar: currency("USD"),
            euro: currency("EUR")
        )
    }

    private func rate(_ rawValue: String, date: String) throws -> Info.RateDomain {
        guard let value = Decimal(string: rawValue, locale: Locale(identifier: "ru_RU")),
              value > 0, !date.isEmpty else {
            throw URLError(.cannotParseResponse)
        }
        return Info.RateDomain(value: value, date: date)
    }
}
