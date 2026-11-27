import Foundation

/// Under-charged Release. Folds Charging back to Roosted and never enters Airborne.
struct ShortMark: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var wetCharge: Double
    var dayKey: Int

    init(id: UUID = UUID(), wetCharge: Double, dayKey: Int) {
        self.id = id
        self.wetCharge = wetCharge
        self.dayKey = dayKey
    }
}
