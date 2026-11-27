import Foundation

/// Aggregate phase of the Roost fold. Hold, Release, and landing are the only folds between these cases.
enum RoostPhase: String, Codable, Sendable, Equatable {
    case roosted
    case charging
    case airborne
}
