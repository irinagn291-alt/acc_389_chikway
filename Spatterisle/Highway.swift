import Foundation

/// Laws of the wet highway. Jump length, charge slope, and pad hits are computed here, never in a view.
enum HighwayLaw {
    static let baseRate = 1.0
    static let baseJump = 120.0
    static let wetGain = 2.0
    static let minCharge = 6.0
    static let landCap = 40.0
    static let islandSpacing = 200.0
    static let padHalfWidth = 40.0

    static func jumpDistance(wetCharge: Double) -> Double {
        baseJump + max(0, wetCharge) * wetGain
    }

    static func island(at index: Int) -> Island {
        Island(
            index: index,
            centerX: Double(index) * islandSpacing,
            padHalfWidth: padHalfWidth
        )
    }

    static func centroidX(fromIsland index: Int, jumpDistance: Double) -> Double {
        island(at: index).centerX + jumpDistance
    }

    static func padHit(fromIsland index: Int, jumpDistance: Double) -> Bool {
        let next = island(at: index + 1)
        return next.contains(centroidX: centroidX(fromIsland: index, jumpDistance: jumpDistance))
    }
}

enum HoldEffect: Sendable, Equatable {
    case charging(wetCharge: Double)
    case refused
}

enum ReleaseEffect: Sendable, Equatable {
    case airborne(jumpDistance: Double)
    case shortMark(wetCharge: Double)
    case refused
    case ignored
}

enum SettleEffect: Sendable, Equatable {
    case hop(islandIndex: Int)
    case plunge(islandIndex: Int)
    case ignored
}

/// Live Roost fold. The highway is this value folded forward. An empty export is Fog.
struct Highway: Sendable, Equatable {
    var phase: RoostPhase
    var wetCharge: WetCharge
    var islandIndex: Int
    var jumpDistance: Double
    var hopMarks: [HopMark]
    var shortMarks: [ShortMark]
    var plungeMark: PlungeMark?
    var ended: Bool
    var dayKey: Int
    var rainBand: RainBand
    var runID: UUID

    static func opening(dayKey: Int, rainBand: RainBand = .medium) -> Highway {
        Highway(
            phase: .roosted,
            wetCharge: WetCharge(0),
            islandIndex: 0,
            jumpDistance: 0,
            hopMarks: [],
            shortMarks: [],
            plungeMark: nil,
            ended: false,
            dayKey: dayKey,
            rainBand: rainBand,
            runID: UUID()
        )
    }

    /// Folds a ledger. No open chain and no finished runs is Fog.
    static func fold(_ record: RunRecord) -> HighwayPicture {
        if let open = record.openRun {
            return HighwayPicture(
                kind: .chain,
                highway: highway(from: open),
                bestIslandIndex: record.bestIslandIndex
            )
        }
        guard let run = record.runs.last else {
            return HighwayPicture(kind: .fog, highway: nil, bestIslandIndex: record.bestIslandIndex)
        }
        return HighwayPicture(
            kind: .chain,
            highway: highway(from: run),
            bestIslandIndex: record.bestIslandIndex
        )
    }

    private static func highway(from run: Run) -> Highway {
        Highway(
            phase: .roosted,
            wetCharge: WetCharge(0),
            islandIndex: run.islandIndex,
            jumpDistance: 0,
            hopMarks: run.hopMarks,
            shortMarks: run.shortMarks,
            plungeMark: run.plungeMark,
            ended: run.ended,
            dayKey: run.dayKey,
            rainBand: .medium,
            runID: run.id
        )
    }

    mutating func hold(frames: Int, band: RainBand) -> HoldEffect {
        guard !ended else { return .refused }
        switch phase {
        case .airborne:
            return .refused
        case .roosted, .charging:
            phase = .charging
            rainBand = band
            wetCharge = wetCharge.accumulated(frames: frames, band: band, baseRate: HighwayLaw.baseRate)
            return .charging(wetCharge: wetCharge.value)
        }
    }

    mutating func release() -> ReleaseEffect {
        guard !ended else { return .ignored }
        switch phase {
        case .airborne:
            return .refused
        case .roosted:
            return .ignored
        case .charging:
            if wetCharge.value < HighwayLaw.minCharge {
                shortMarks.append(ShortMark(wetCharge: wetCharge.value, dayKey: dayKey))
                wetCharge = WetCharge(0)
                jumpDistance = 0
                phase = .roosted
                return .shortMark(wetCharge: shortMarks.last?.wetCharge ?? 0)
            }
            jumpDistance = HighwayLaw.jumpDistance(wetCharge: wetCharge.value)
            phase = .airborne
            return .airborne(jumpDistance: jumpDistance)
        }
    }

    mutating func land(verticalSpeed: Double) -> SettleEffect {
        guard phase == .airborne, !ended else { return .ignored }
        let onPad = HighwayLaw.padHit(fromIsland: islandIndex, jumpDistance: jumpDistance)
        if onPad && verticalSpeed < HighwayLaw.landCap {
            let landed = islandIndex + 1
            hopMarks.append(
                HopMark(
                    islandIndex: landed,
                    jumpDistance: jumpDistance,
                    wetCharge: wetCharge.value,
                    dayKey: dayKey
                )
            )
            islandIndex = landed
            wetCharge = WetCharge(0)
            jumpDistance = 0
            phase = .roosted
            return .hop(islandIndex: landed)
        }
        return plunge()
    }

    mutating func miss() -> SettleEffect {
        guard phase == .airborne, !ended else { return .ignored }
        return plunge()
    }

    func exportRun() -> Run {
        Run(
            id: runID,
            dayKey: dayKey,
            islandIndex: islandIndex,
            hopMarks: hopMarks,
            shortMarks: shortMarks,
            plungeMark: plungeMark,
            ended: ended || plungeMark != nil
        )
    }

    private mutating func plunge() -> SettleEffect {
        plungeMark = PlungeMark(
            islandIndex: islandIndex,
            jumpDistance: jumpDistance,
            dayKey: dayKey
        )
        ended = true
        phase = .roosted
        jumpDistance = 0
        wetCharge = WetCharge(0)
        return .plunge(islandIndex: islandIndex)
    }
}

enum HighwayPictureKind: Sendable, Equatable {
    case fog
    case chain
}

/// What the desk shows between the record and the canvas.
struct HighwayPicture: Sendable, Equatable {
    var kind: HighwayPictureKind
    var highway: Highway?
    var bestIslandIndex: Int
}
