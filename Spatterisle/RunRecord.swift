import Foundation

/// Calendar day as YYYYMMDD. Best chains are keyed by this integer.
enum DayKey {
    static func make(_ date: Date = Date(), calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    static func shifting(_ key: Int, by days: Int, calendar: Calendar = .current) -> Int {
        var parts = DateComponents()
        parts.year = key / 10_000
        parts.month = (key / 100) % 100
        parts.day = key % 100
        guard let date = calendar.date(from: parts),
              let shifted = calendar.date(byAdding: .day, value: days, to: date) else {
            return key
        }
        return make(shifted, calendar: calendar)
    }
}

/// Single persisted root. Runs, marks, Fog, and the best island index share one document.
struct RunRecord: Codable, Sendable, Equatable {
    var schemaVersion: Int
    var runs: [Run]
    var openRun: Run?
    var fogs: [Fog]
    var bestIslandIndex: Int
    var bestByDay: [Int: Int]

    static let currentSchema = 1

    static let empty = RunRecord(
        schemaVersion: currentSchema,
        runs: [],
        openRun: nil,
        fogs: [],
        bestIslandIndex: 0,
        bestByDay: [:]
    )

    var isFogLedger: Bool { runs.isEmpty }

    init(
        schemaVersion: Int = RunRecord.currentSchema,
        runs: [Run],
        openRun: Run? = nil,
        fogs: [Fog],
        bestIslandIndex: Int,
        bestByDay: [Int: Int]
    ) {
        self.schemaVersion = schemaVersion
        self.runs = runs
        self.openRun = openRun
        self.fogs = fogs
        self.bestIslandIndex = bestIslandIndex
        self.bestByDay = bestByDay
    }

    enum CodingKeys: String, CodingKey {
        case schemaVersion
        case runs
        case openRun
        case fogs
        case bestIslandIndex
        case bestByDay
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 0
        switch version {
        case 1:
            schemaVersion = 1
            runs = try container.decodeIfPresent([Run].self, forKey: .runs) ?? []
            openRun = try container.decodeIfPresent(Run.self, forKey: .openRun)
            fogs = try container.decodeIfPresent([Fog].self, forKey: .fogs) ?? []
            bestIslandIndex = try container.decodeIfPresent(Int.self, forKey: .bestIslandIndex) ?? 0
            bestByDay = try container.decodeIfPresent([Int: Int].self, forKey: .bestByDay) ?? [:]
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .schemaVersion,
                in: container,
                debugDescription: "Unknown RunRecord schema \(version)"
            )
        }
    }

    /// Empty play becomes Fog. An open chain stays out of `runs` until it ends.
    func accepting(_ run: Run) -> RunRecord {
        var copy = self
        if let open = copy.openRun, open.id != run.id {
            copy.runs.append(open)
            copy.openRun = nil
        }
        if run.isEmpty {
            copy.fogs.append(Fog(dayKey: run.dayKey))
            copy.openRun = nil
            return copy
        }
        if run.ended {
            copy.openRun = nil
            copy.runs.append(run)
        } else {
            copy.openRun = run
        }
        if run.islandIndex > copy.bestIslandIndex {
            copy.bestIslandIndex = run.islandIndex
        }
        let prior = copy.bestByDay[run.dayKey] ?? 0
        if run.islandIndex > prior {
            copy.bestByDay[run.dayKey] = run.islandIndex
        }
        return copy
    }
}
