import Foundation

/// One hold-release chain on the highway. Marks live here. The best index is derived when the record seals.
struct Run: Codable, Sendable, Equatable, Identifiable {
    var id: UUID
    var dayKey: Int
    var islandIndex: Int
    var hopMarks: [HopMark]
    var shortMarks: [ShortMark]
    var plungeMark: PlungeMark?
    var ended: Bool

    init(
        id: UUID = UUID(),
        dayKey: Int,
        islandIndex: Int = 0,
        hopMarks: [HopMark] = [],
        shortMarks: [ShortMark] = [],
        plungeMark: PlungeMark? = nil,
        ended: Bool = false
    ) {
        self.id = id
        self.dayKey = dayKey
        self.islandIndex = islandIndex
        self.hopMarks = hopMarks
        self.shortMarks = shortMarks
        self.plungeMark = plungeMark
        self.ended = ended
    }

    var isEmpty: Bool {
        hopMarks.isEmpty && shortMarks.isEmpty && plungeMark == nil
    }
}
