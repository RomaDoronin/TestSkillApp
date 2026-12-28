import Foundation

nonisolated struct TerrainService: Sendable {
    func tile(zoom: Int, x: Int, y: Int) async throws -> TerrainTileDTO {
        let path = "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/\(zoom)/\(x)/\(y).png"
        guard let url = URL(string: path) else { throw URLError(.badURL) }
        let request = URLRequest(url: url, timeoutInterval: 25)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return TerrainTileDTO(png: data)
    }
}
