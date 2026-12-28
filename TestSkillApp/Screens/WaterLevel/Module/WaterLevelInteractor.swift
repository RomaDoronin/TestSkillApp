//
//  WaterLevelInteractor.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import MapKit

protocol WaterLevelInteractor: Actor {
    func viewDidAppear() async
    func sliderDidChange(level: Int) async
}

protocol WaterLevelPresenter: RDPresenter {
    func present(_: WaterLevel.Presentation) async
}

actor WaterLevelLogic: WaterLevelInteractor {
    private let presenter: WaterLevelPresenter
    private let worker: WaterLevelWorker
    private var terrain: TerrainDomain?
    private var range = 0.0...1.0

    init(presenter: WaterLevelPresenter, worker: WaterLevelWorker) {
        self.presenter = presenter
        self.worker = worker
    }

    func viewDidAppear() async {
        if terrain != nil { return }
        await presenter.present(.locating)
        let center: CLLocationCoordinate2D
        do {
            center = try await worker.location()
            try Task.checkCancellation()
        } catch {
            guard !Task.isCancelled else { return }
            let denied = (error as? CLError)?.code == .denied
            let message = denied
                ? "Включите службы геолокации и разрешите приложению доступ к геопозиции."
                : "Не удалось определить местоположение. Попробуйте ещё раз."
            await presenter.present(.failed(message, settings: denied))
            return
        }

        await presenter.present(.loading)
        do {
            let data = try await worker.terrain(at: center)
            try Task.checkCancellation()
            let heights = data.heights.filter { $0 != .max }.sorted()
            guard !heights.isEmpty else { throw TerrainError.outsideCoverage }
            // Trim the lowest and highest 3% only for the slider bounds.
            let trim = heights.count / 33
            let low = heights[trim]
            let high = heights[heights.count - 1 - trim]
            range = Double(low)...Double(high)
            terrain = data
            await sliderDidChange(level: heights[heights.count / 4])
        } catch {
            guard !Task.isCancelled else { return }
            let message = error is TerrainError
                ? "Для этого района нет карты высот."
                : "Не удалось загрузить рельеф. Проверьте подключение к интернету."
            await presenter.present(.failed(message, settings: false))
        }
    }

    func sliderDidChange(level: Int) async {
        guard let terrain, !Task.isCancelled else { return }
        let pixels = terrain.heights.map { $0 <= level ? UInt32(0x007AFFFF).bigEndian : 0 }
        let bytes = pixels.withUnsafeBytes { Data($0) }
        guard let provider = CGDataProvider(data: bytes as CFData),
              let image = CGImage(width: terrain.size, height: terrain.size,
                                  bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: terrain.size * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: false,
                                  intent: .defaultIntent) else {
            self.terrain = nil
            await presenter.present(.failed("Не удалось построить карту.", settings: false))
            return
        }
        guard !Task.isCancelled else { return }
        await presenter.present(.ready(.init(center: terrain.center, radius: TerrainDomain.radius,
                                              bounds: terrain.bounds,
                                              range: range, level: level, water: image)))
    }
}
