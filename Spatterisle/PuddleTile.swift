import Foundation

/// A road tile that mirrors the chicken. Presentation places these on the asphalt band.
struct PuddleTile: Codable, Sendable, Equatable, Identifiable {
    var id: Int
    var laneX: Double
    var mirrorsChicken: Bool

    static func along(islandCount: Int, spacing: Double) -> [PuddleTile] {
        guard islandCount > 0 else { return [] }
        return (0..<islandCount).map { index in
            PuddleTile(id: index, laneX: Double(index) * spacing, mirrorsChicken: true)
        }
    }
}
