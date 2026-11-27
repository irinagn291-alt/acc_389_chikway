import Foundation

/// A missed pad. Ends the run. Written from Airborne only.
struct PlungeMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var islandIndex: Int
    var jumpDistance: Double
    var dayKey: Int

    init(id: UUID = UUID(), islandIndex: Int, jumpDistance: Double, dayKey: Int) {
        self.id = id
        self.islandIndex = islandIndex
        self.jumpDistance = jumpDistance
        self.dayKey = dayKey
    }
}
