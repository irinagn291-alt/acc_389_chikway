import Foundation

/// A legal roost on the next island pad. Appended only from Airborne.
struct HopMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var islandIndex: Int
    var jumpDistance: Double
    var wetCharge: Double
    var dayKey: Int

    init(
        id: UUID = UUID(),
        islandIndex: Int,
        jumpDistance: Double,
        wetCharge: Double,
        dayKey: Int
    ) {
        self.id = id
        self.islandIndex = islandIndex
        self.jumpDistance = jumpDistance
        self.wetCharge = wetCharge
        self.dayKey = dayKey
    }
}
