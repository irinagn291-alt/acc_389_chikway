import Foundation

/// One rain-slick pad on the highway. Index 0 is the opening roost.
struct Island: Codable, Sendable, Equatable, Identifiable {
    var index: Int
    var centerX: Double
    var padHalfWidth: Double

    var id: Int { index }

    func contains(centroidX: Double) -> Bool {
        abs(centroidX - centerX) <= padHalfWidth
    }
}
