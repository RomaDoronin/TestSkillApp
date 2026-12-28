//
//  RatesService.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import Foundation

protocol RatesService: Sendable {
    func fetchRates() async throws -> (currencies: ValCursDTO, metals: MetallDTO)
}

actor CBRRatesService: RatesService {
    func fetchRates() async throws -> (currencies: ValCursDTO, metals: MetallDTO) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "Europe/Moscow")
        formatter.dateFormat = "dd/MM/yyyy"

        let now = Date()
        let today = formatter.string(from: now)
        // В выходные и праздники новых котировок металлов может не быть.
        let start = formatter.string(from: now.addingTimeInterval(-21 * 86400))
        async let currencies = request("XML_daily.asp?date_req=\(today)")
        async let metals = request("xml_metall.asp?date_req1=\(start)&date_req2=\(today)")
        let (currencyData, metalData) = try await (currencies, metals)
        return (
            try RatesXMLParser().currencies(from: currencyData),
            try RatesXMLParser().metals(from: metalData)
        )
    }

    private func request(_ path: String) async throws -> Data {
        guard let url = URL(string: "https://www.cbr.ru/scripts/\(path)") else {
            throw URLError(.badURL)
        }
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return data
    }
}

private nonisolated final class RatesXMLParser: NSObject, XMLParserDelegate {
    private var root: [String: String] = [:]
    private var rows: [[String: String]] = []
    private var fields: [String: String] = [:]
    private var text = ""

    func currencies(from data: Data) throws -> ValCursDTO {
        try parse(data)
        let valutes = try rows.map { row in
            try ValuteDTO(
                id: row.required("ID"),
                numCode: row.required("NumCode"),
                charCode: row.required("CharCode"),
                nominal: row.required("Nominal"),
                name: row.required("Name"),
                value: row.required("Value"),
                vunitRate: row.required("VunitRate")
            )
        }
        return try ValCursDTO(date: root.required("Date"), name: root.required("name"), valutes: valutes)
    }

    func metals(from data: Data) throws -> MetallDTO {
        try parse(data)
        let records = try rows.map { row in
            try MetalRecordDTO(
                date: row.required("Date"),
                code: row.required("Code"),
                buy: row.required("Buy"),
                sell: row.required("Sell")
            )
        }
        return try MetallDTO(
            fromDate: root.required("FromDate"),
            toDate: root.required("ToDate"),
            name: root.required("name"),
            records: records
        )
    }

    private func parse(_ data: Data) throws {
        let parser = XMLParser(data: data)
        parser.delegate = self
        guard parser.parse() else { throw URLError(.cannotParseResponse) }
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String,
                namespaceURI: String?, qualifiedName: String?, attributes: [String: String]) {
        text = ""
        switch elementName {
        case "ValCurs", "Metall":
            root = attributes
        case "Valute", "Record":
            fields = attributes
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        text += string
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String,
                namespaceURI: String?, qualifiedName: String?) {
        switch elementName {
        case "Valute", "Record":
            rows.append(fields)
        case "ValCurs", "Metall":
            break
        default:
            fields[elementName] = text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }
}

private extension Dictionary where Key == String, Value == String {
    nonisolated func required(_ key: String) throws -> String {
        guard let value = self[key] else { throw URLError(.cannotParseResponse) }
        return value
    }
}
