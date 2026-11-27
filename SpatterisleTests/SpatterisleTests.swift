import XCTest
@testable import Spatterisle

final class SpatterisleTests: XCTestCase {
    func testLongerHoldOnWetRoadMakesALongerJump() {
        var brief = Highway.opening(dayKey: 20261022)
        var longer = Highway.opening(dayKey: 20261022)
        XCTAssertEqual(brief.hold(frames: 30, band: .medium), .charging(wetCharge: 30))
        XCTAssertEqual(longer.hold(frames: 50, band: .medium), .charging(wetCharge: 50))
        guard case .airborne(let shortJump) = brief.release() else {
            return XCTFail("Expected airborne")
        }
        guard case .airborne(let longJump) = longer.release() else {
            return XCTFail("Expected airborne")
        }
        XCTAssertEqual(shortJump, HighwayLaw.jumpDistance(wetCharge: 30))
        XCTAssertEqual(longJump, HighwayLaw.jumpDistance(wetCharge: 50))
        XCTAssertGreaterThan(longJump, shortJump)
        XCTAssertEqual(brief.phase, .airborne)
        XCTAssertEqual(longer.phase, .airborne)
    }

    func testRainBandMultiplierChangesWetChargeSlope() {
        var slow = Highway.opening(dayKey: 20261022)
        var dash = Highway.opening(dayKey: 20261022)
        _ = slow.hold(frames: 20, band: .slow)
        _ = dash.hold(frames: 20, band: .dash)
        XCTAssertEqual(slow.wetCharge.value, 20 * HighwayLaw.baseRate * RainBand.slow.multiplier)
        XCTAssertEqual(dash.wetCharge.value, 20 * HighwayLaw.baseRate * RainBand.dash.multiplier)
        XCTAssertGreaterThan(dash.wetCharge.value, slow.wetCharge.value)
    }

    func testReleaseWhileAirborneIsRefused() {
        var highway = chargedAirborne()
        let distance = highway.jumpDistance
        let charge = highway.wetCharge
        XCTAssertEqual(highway.release(), .refused)
        XCTAssertEqual(highway.phase, .airborne)
        XCTAssertEqual(highway.jumpDistance, distance)
        XCTAssertEqual(highway.wetCharge, charge)
        XCTAssertTrue(highway.hopMarks.isEmpty)
        XCTAssertTrue(highway.shortMarks.isEmpty)
        XCTAssertNil(highway.plungeMark)
    }

    func testHoldWhileAirborneIsRefused() {
        var highway = chargedAirborne()
        let charge = highway.wetCharge.value
        XCTAssertEqual(highway.hold(frames: 12, band: .dash), .refused)
        XCTAssertEqual(highway.phase, .airborne)
        XCTAssertEqual(highway.wetCharge.value, charge)
    }

    func testReleaseBelowMinChargeWritesShortMarkAndStaysRoosted() {
        var highway = Highway.opening(dayKey: 20261022)
        _ = highway.hold(frames: 4, band: .medium)
        XCTAssertLessThan(highway.wetCharge.value, HighwayLaw.minCharge)
        guard case .shortMark = highway.release() else {
            return XCTFail("Expected short mark")
        }
        XCTAssertEqual(highway.phase, .roosted)
        XCTAssertEqual(highway.jumpDistance, 0)
        XCTAssertEqual(highway.shortMarks.count, 1)
        XCTAssertNotEqual(highway.phase, .airborne)
        XCTAssertTrue(highway.hopMarks.isEmpty)
    }

    func testPadHitWritesHopMarkAndFoldsBackToRoosted() {
        var highway = chargedAirborne(frames: 40, band: .medium)
        XCTAssertTrue(HighwayLaw.padHit(fromIsland: 0, jumpDistance: highway.jumpDistance))
        XCTAssertEqual(highway.land(verticalSpeed: 10), .hop(islandIndex: 1))
        XCTAssertEqual(highway.phase, .roosted)
        XCTAssertEqual(highway.islandIndex, 1)
        XCTAssertEqual(highway.wetCharge.value, 0)
        XCTAssertEqual(highway.hopMarks.count, 1)
        XCTAssertEqual(highway.hopMarks[0].islandIndex, 1)
        XCTAssertNil(highway.plungeMark)
    }

    func testMissWritesPlungeMarkAndEndsTheRun() {
        var highway = chargedAirborne(frames: 40, band: .dash)
        XCTAssertFalse(HighwayLaw.padHit(fromIsland: 0, jumpDistance: highway.jumpDistance))
        XCTAssertEqual(highway.land(verticalSpeed: 4), .plunge(islandIndex: 0))
        XCTAssertTrue(highway.ended)
        XCTAssertNotNil(highway.plungeMark)
        XCTAssertEqual(highway.hold(frames: 10, band: .medium), .refused)
    }

    func testOverSpeedOnPadIsAPlunge() {
        var highway = chargedAirborne(frames: 40, band: .medium)
        XCTAssertEqual(highway.land(verticalSpeed: HighwayLaw.landCap + 1), .plunge(islandIndex: 0))
        XCTAssertTrue(highway.hopMarks.isEmpty)
    }

    func testReleaseWhileRoostedIsIgnored() {
        var highway = Highway.opening(dayKey: 20261022)
        XCTAssertEqual(highway.release(), .ignored)
        XCTAssertEqual(highway.phase, .roosted)
        XCTAssertTrue(highway.shortMarks.isEmpty)
    }

    func testEmptyLedgerFoldsToFogAndEmptyRunWritesFog() {
        let picture = Highway.fold(.empty)
        XCTAssertEqual(picture.kind, .fog)
        XCTAssertNil(picture.highway)
        let sealed = RunRecord.empty.accepting(Run(dayKey: 20261022))
        XCTAssertTrue(sealed.runs.isEmpty)
        XCTAssertEqual(sealed.fogs.count, 1)
        XCTAssertEqual(Highway.fold(sealed).kind, .fog)
    }

    func testArchitectureFoldMatchesHoldReleaseLand() {
        var highway = Highway.opening(dayKey: 20261022, rainBand: .medium)
        XCTAssertEqual(highway.phase, .roosted)
        _ = highway.hold(frames: 40, band: .medium)
        XCTAssertEqual(highway.phase, .charging)
        _ = highway.release()
        XCTAssertEqual(highway.phase, .airborne)
        XCTAssertEqual(
            highway.jumpDistance,
            HighwayLaw.baseJump + highway.wetCharge.value * HighwayLaw.wetGain
        )
        _ = highway.land(verticalSpeed: 1)
        XCTAssertEqual(highway.phase, .roosted)
        var record = RunRecord.empty.accepting(highway.exportRun())
        XCTAssertEqual(record.bestIslandIndex, 1)
        XCTAssertEqual(record.bestByDay[20261022], 1)
        XCTAssertEqual(Highway.fold(record).kind, .chain)
        record = record.accepting(Run(dayKey: 20261022))
        XCTAssertEqual(record.fogs.count, 1)
    }

    func testPersistenceRoundTrip() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("spatterisle-tests-\(UUID().uuidString)", isDirectory: true)
        let suite = "spi.tests.\(UUID().uuidString)"
        let store = RunRecordStore(directory: directory, suiteName: suite)
        var highway = Highway.opening(dayKey: 20261022)
        _ = highway.hold(frames: 40, band: .medium)
        _ = highway.release()
        _ = highway.land(verticalSpeed: 5)
        let record = RunRecord.empty.accepting(highway.exportRun())
        try await store.write(record)
        let reloaded = RunRecordStore(directory: directory, suiteName: suite)
        let loaded = await reloaded.load()
        XCTAssertNil(loaded.notice)
        XCTAssertEqual(loaded.record.openRun?.hopMarks.count, 1)
        XCTAssertEqual(loaded.record.bestIslandIndex, 1)
        XCTAssertEqual(loaded.record.schemaVersion, 1)
        let mirrored = UserDefaults(suiteName: suite)?.data(forKey: RunRecordStore.defaultsKey)
        XCTAssertNotNil(mirrored)
        try await reloaded.resetAllData()
        let cleared = await reloaded.load()
        XCTAssertTrue(cleared.record.runs.isEmpty)
        XCTAssertNil(cleared.record.openRun)
        try? FileManager.default.removeItem(at: directory)
        UserDefaults().removePersistentDomain(forName: suite)
    }

    func testCorruptFileFallsBackToBackupThenEmpty() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("spatterisle-corrupt-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let suite = "spi.corrupt.\(UUID().uuidString)"
        let store = RunRecordStore(directory: directory, suiteName: suite)
        let good = RunRecord.empty.accepting(
            Run(dayKey: 20261022, islandIndex: 3, hopMarks: [
                HopMark(islandIndex: 3, jumpDistance: 200, wetCharge: 40, dayKey: 20261022)
            ], ended: true)
        )
        try await store.write(good)
        try await store.write(good)
        let file = directory.appendingPathComponent("run_record.json")
        try Data("not-json".utf8).write(to: file, options: .atomic)
        let restored = await store.load()
        XCTAssertEqual(restored.record.bestIslandIndex, 3)
        XCTAssertNotNil(restored.notice)
        try Data("still-bad".utf8).write(to: file, options: .atomic)
        try Data("also-bad".utf8).write(to: file.appendingPathExtension("backup"), options: .atomic)
        UserDefaults(suiteName: suite)?.removeObject(forKey: RunRecordStore.defaultsKey)
        let empty = await store.load()
        XCTAssertTrue(empty.record.runs.isEmpty)
        XCTAssertNotNil(empty.notice)
        try? FileManager.default.removeItem(at: directory)
    }

    func testReviewLaunchParsesScreenArgument() {
        XCTAssertNil(ReviewLaunch.screen(in: ["Spatterisle"]))
        XCTAssertNil(ReviewLaunch.screen(in: ["Spatterisle", "-ReviewScreen"]))
        XCTAssertEqual(
            ReviewLaunch.screen(in: ["Spatterisle", "-ReviewScreen", "today"]),
            "today"
        )
        XCTAssertEqual(
            ReviewLaunch.screen(in: ["Spatterisle", "-ReviewScreen", "log"]),
            "log"
        )
        XCTAssertEqual(
            ReviewLaunch.screen(in: ["Spatterisle", "-ReviewScreen", "goals"]),
            "goals"
        )
        XCTAssertEqual(ReviewLaunch.screen, ReviewLaunch.screen(in: ProcessInfo.processInfo.arguments))
    }

    private func chargedAirborne(frames: Int = 40, band: RainBand = .medium) -> Highway {
        var highway = Highway.opening(dayKey: 20261022)
        _ = highway.hold(frames: frames, band: band)
        _ = highway.release()
        return highway
    }
}
