import Foundation

/// Three-speed rain schedule. The multiplier is the slope of wet charge while Charging.
enum RainBand: String, Codable, Sendable, Equatable, CaseIterable {
    case slow
    case medium
    case dash

    /// Charge frames scale by this factor. Medium is the simulator opening band.
    var multiplier: Double {
        switch self {
        case .slow: return 0.5
        case .medium: return 1.0
        case .dash: return 2.0
        }
    }
}

/// Seeded cycle Slow, Medium, Dash. The live scene will read `band(atFrame:)`.
struct RainBandSchedule: Sendable, Equatable {
    var seed: UInt64
    var framesPerBand: Int

    init(seed: UInt64 = 1, framesPerBand: Int = 180) {
        self.seed = seed
        self.framesPerBand = max(1, framesPerBand)
    }

    func band(atFrame frame: Int) -> RainBand {
        let order = RainBand.allCases
        let slot = (max(0, frame) / framesPerBand) % order.count
        let shifted = (slot + Int(seed % UInt64(order.count))) % order.count
        return order[shifted]
    }
}
