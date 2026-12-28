//
//  WaterLevelProxy.swift
//  TestSkillApp
//
//  Created by Доронин Роман Олегович on 23.12.2026.
//  Copyright (c) 2026 M.Tex. All rights reserved.
//

import MapKit
import ImageIO

actor WaterLevelProxy: WaterLevelWorker {
    private let service = TerrainService()

    func location() async throws -> CLLocationCoordinate2D {
        try await LocationService().location()
    }

    func terrain(at center: CLLocationCoordinate2D) async throws -> TerrainDomain {
        guard abs(center.latitude) < 84.75 else { throw TerrainError.outsideCoverage }
        let radius = TerrainDomain.radius
        let point = MKMapPoint(center)
        let scale = MKMapPointsPerMeterAtLatitude(center.latitude)
        // Leave room for the change in Mercator scale towards the pole.
        let half = radius * scale * 1.04
        let bounds = MKMapRect(x: point.x - half, y: point.y - half, width: 2 * half, height: 2 * half)
        let grid = try await tiles(in: bounds)
        let size = 512
        let step = bounds.width / Double(size)
        var heights = [Int](repeating: .max, count: size * size)
        for row in 0..<size {
            try Task.checkCancellation()
            let y = bounds.minY + (Double(row) + 0.5) * step
            for column in 0..<size {
                let x = bounds.minX + (Double(column) + 0.5) * step
                guard point.distance(to: MKMapPoint(x: x, y: y)) <= radius else { continue }
                heights[row * size + column] = grid.height(x: x, y: y)
            }
        }
        return TerrainDomain(center: center, bounds: bounds, size: size, heights: heights)
    }

    private func tiles(in bounds: MKMapRect) async throws -> TileGrid {
        // Keep the viewport between two and four tiles across at any latitude.
        let zoom = Int(ceil(log2(2 * MKMapRect.world.width / bounds.width)))
        let count = 1 << zoom
        let width = MKMapRect.world.width / Double(count)
        let columns = Int(floor(bounds.minX / width))...Int(floor(bounds.maxX / width))
        let rows = Int(floor(bounds.minY / width))...Int(floor(bounds.maxY / width))
        return try await withThrowingTaskGroup(of: (Int, [Int]).self) { group in
            for y in rows {
                for x in columns {
                    group.addTask { [service] in
                        let wrappedX = (x + count) % count
                        let tile = try await service.tile(zoom: zoom, x: wrappedX, y: y)
                        let index = (y - rows.lowerBound) * columns.count + x - columns.lowerBound
                        return (index, try Self.decode(tile))
                    }
                }
            }
            var tiles = [[Int]](repeating: [], count: rows.count * columns.count)
            for try await (index, pixels) in group { tiles[index] = pixels }
            return TileGrid(width: width, columns: columns, rows: rows, tiles: tiles)
        }
    }

    nonisolated static func decode(_ tile: TerrainTileDTO) throws -> [Int] {
        guard let source = CGImageSourceCreateWithData(tile.png as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
              image.width == 256, image.height == 256 else { throw URLError(.cannotDecodeContentData) }
        var rgba = [UInt8](repeating: 0, count: 256 * 256 * 4)
        try rgba.withUnsafeMutableBytes { bytes in
            guard let context = CGContext(data: bytes.baseAddress, width: 256, height: 256,
                                          bitsPerComponent: 8, bytesPerRow: 1024,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            else { throw URLError(.cannotDecodeContentData) }
            context.draw(image, in: CGRect(x: 0, y: 0, width: 256, height: 256))
        }
        // Terrarium: R * 256 + G + B / 256 - 32768, rounded to the nearest metre.
        return stride(from: 0, to: rgba.count, by: 4).map { i in
            let whole = Int(rgba[i]) * 256 + Int(rgba[i + 1]) - 32768
            return whole + (rgba[i + 2] >= 128 ? 1 : 0)
        }
    }
}

private struct TileGrid {
    let width: Double
    let columns: ClosedRange<Int>
    let rows: ClosedRange<Int>
    let tiles: [[Int]]

    nonisolated func height(x: Double, y: Double) -> Int {
        let px = Int(floor(x / width * 256)) - columns.lowerBound * 256
        let py = Int(floor(y / width * 256)) - rows.lowerBound * 256
        let tile = tiles[py / 256 * columns.count + px / 256]
        return tile[py % 256 * 256 + px % 256]
    }
}
