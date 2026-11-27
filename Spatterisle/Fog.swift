import Foundation

/// Empty ledger or an empty run. The fold writes Fog instead of a blank chain.
struct Fog: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var dayKey: Int

    init(id: UUID = UUID(), dayKey: Int) {
        self.id = id
        self.dayKey = dayKey
    }
}
