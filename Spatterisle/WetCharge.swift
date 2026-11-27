import Foundation

/// Accumulated hold on wet asphalt. Jump length reads this value. It is not a stored score.
struct WetCharge: Codable, Sendable, Equatable {
    var value: Double

    init(_ value: Double = 0) {
        self.value = max(0, value)
    }

    func accumulated(frames: Int, band: RainBand, baseRate: Double) -> WetCharge {
        let added = Double(max(0, frames)) * baseRate * band.multiplier
        return WetCharge(value + added)
    }
}
