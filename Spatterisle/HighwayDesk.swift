import Foundation

/// State between the RunRecord and the highway canvas. Views call this type. They do not touch the store.
@MainActor
final class HighwayDesk: ObservableObject {
    @Published private(set) var record: RunRecord
    @Published private(set) var highway: Highway
    @Published private(set) var picture: HighwayPicture
    @Published private(set) var notice: String?
    @Published private(set) var puddles: [PuddleTile]
    @Published private(set) var onboardingDone = false
    @Published private(set) var hapticsEnabled = true
    @Published private(set) var booted = false

    private let store: RunRecordStore
    private var saveTask: Task<Void, Never>?
    private var didBoot = false

    init(store: RunRecordStore, dayKey: Int = DayKey.make()) {
        self.store = store
        let opening = Highway.opening(dayKey: dayKey)
        self.record = .empty
        self.highway = opening
        self.picture = Highway.fold(.empty)
        self.puddles = PuddleTile.along(islandCount: 2, spacing: HighwayLaw.islandSpacing)
    }

    func bootstrap() async {
        guard !didBoot else { return }
        didBoot = true
        let loaded = await store.load()
        record = loaded.record
        notice = loaded.notice
        if ReviewLaunch.screen != nil, let seeded = try? await store.seedDemoIfNeeded(dayKey: highway.dayKey) {
            record = seeded
        }
        picture = Highway.fold(record)
        restorePlayableHighway()
        refreshPuddles()
        onboardingDone = await store.isOnboardingComplete()
        hapticsEnabled = await store.isHapticsEnabled()
        booted = true
    }

    func finishOnboarding() async {
        await store.setOnboardingComplete(true)
        onboardingDone = true
    }

    func replayOnboarding() {
        onboardingDone = false
        Task { [store] in
            await store.setOnboardingComplete(false)
        }
    }

    func setHapticsEnabled(_ enabled: Bool) {
        hapticsEnabled = enabled
        Task { [store] in
            await store.setHapticsEnabled(enabled)
        }
    }

    /// A finished chain stays in the ledger. The next hold starts roosted, in range of the next pad.
    func beginFreshRoost() {
        highway = Highway.opening(dayKey: DayKey.make(), rainBand: .medium)
        refreshPuddles()
    }

    /// Idle roost follows the calendar day, including the short and long days around daylight saving.
    func alignDayIfIdle() {
        let today = DayKey.make()
        guard today != highway.dayKey else { return }
        guard highway.phase == .roosted, !highway.ended else { return }
        guard highway.hopMarks.isEmpty, highway.shortMarks.isEmpty, highway.plungeMark == nil else { return }
        highway = Highway.opening(dayKey: today, rainBand: .medium)
        refreshPuddles()
    }

    func retryLoad() async {
        didBoot = false
        booted = false
        await bootstrap()
    }

    func hold(frames: Int, band: RainBand) -> HoldEffect {
        let effect = highway.hold(frames: frames, band: band)
        refreshPuddles()
        return effect
    }

    func release() -> ReleaseEffect {
        let effect = highway.release()
        if case .shortMark = effect {
            persist()
        }
        return effect
    }

    func land(verticalSpeed: Double) -> SettleEffect {
        let effect = highway.land(verticalSpeed: verticalSpeed)
        if case .ignored = effect {
            return effect
        }
        persist()
        return effect
    }

    func miss() -> SettleEffect {
        let effect = highway.miss()
        if case .ignored = effect {
            return effect
        }
        persist()
        return effect
    }

    func sealEmptyRun() {
        record = record.accepting(Run(dayKey: highway.dayKey))
        picture = Highway.fold(record)
        scheduleSave()
    }

    func flushForSceneChange() {
        saveTask?.cancel()
        saveTask = nil
        let snapshot = record
        Task { [store] in
            do {
                try await store.write(snapshot)
            } catch {
                await MainActor.run {
                    self.notice = "Could not save the run record. \(error.localizedDescription)"
                }
            }
        }
    }

    func resetAllData() {
        saveTask?.cancel()
        saveTask = nil
        record = .empty
        highway = Highway.opening(dayKey: highway.dayKey)
        picture = Highway.fold(record)
        notice = nil
        hapticsEnabled = true
        Task { [store] in
            do {
                try await store.resetAllData()
            } catch {
                await MainActor.run {
                    self.notice = "Could not reset the run record. \(error.localizedDescription)"
                }
            }
        }
    }

    /// An open chain is restored. A finished chain or an empty ledger opens a live roost so the hold is enabled.
    private func restorePlayableHighway() {
        if let live = picture.highway, picture.kind == .chain, !live.ended {
            highway = live
            highway.phase = .roosted
            highway.rainBand = .medium
            highway.wetCharge = WetCharge(0)
            highway.jumpDistance = 0
        } else {
            highway = Highway.opening(dayKey: highway.dayKey, rainBand: .medium)
        }
    }

    private func persist() {
        record = record.accepting(highway.exportRun())
        picture = Highway.fold(record)
        refreshPuddles()
        scheduleSave()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        let snapshot = record
        saveTask = Task { [store] in
            do {
                try await Task.sleep(nanoseconds: 250_000_000)
            } catch is CancellationError {
                return
            } catch {
                await MainActor.run {
                    self.notice = "Could not save the run record. \(error.localizedDescription)"
                }
                return
            }
            if Task.isCancelled { return }
            do {
                try await store.write(snapshot)
            } catch {
                await MainActor.run {
                    self.notice = "Could not save the run record. \(error.localizedDescription)"
                }
            }
        }
    }

    private func refreshPuddles() {
        let next = PuddleTile.along(
            islandCount: max(2, highway.islandIndex + 2),
            spacing: HighwayLaw.islandSpacing
        )
        if next != puddles {
            puddles = next
        }
    }
}
