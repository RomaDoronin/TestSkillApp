//
//  WaterLevelData.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import MapKit

enum TerrainError: Error { case outsideCoverage }

nonisolated struct TerrainDomain: Sendable {
    static let radius = 30_000.0
    let center: CLLocationCoordinate2D
    let bounds: MKMapRect
    let size: Int
    // Int.max marks cells outside the survey circle.
    let heights: [Int]
}

extension WaterLevel {
    nonisolated enum Presentation: Sendable {
        case locating
        case loading
        case failed(String, settings: Bool)
        case ready(MapModel)
    }

    nonisolated struct MapModel: Sendable {
        let center: CLLocationCoordinate2D
        let radius: Double
        let bounds: MKMapRect
        let range: ClosedRange<Double>
        let level: Int
        let water: CGImage
    }
}
