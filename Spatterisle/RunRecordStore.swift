import Foundation

enum RunRecordStoreError: Error, Sendable, Equatable {
    case backupFailed(String)
    case writeFailed(String)
    case unreadable(String)
}

/// Projects one RunRecord onto disk and `spi.run_record.v1`. Memory in the desk stays the source of truth.
actor RunRecordStore {
    static let defaultsKey = "spi.run_record.v1"
    static let demoKey = "spi.demo.v2"
    static let onboardingKey = "spi.onboarding.complete"
    static let hapticsKey = "spi.haptics.v1"

    private let fileURL: URL
    private let defaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(directory: URL, suiteName: String?) {
        self.fileURL = directory.appendingPathComponent("run_record.json")
        self.defaults = suiteName.flatMap { UserDefaults(suiteName: $0) } ?? .standard
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        self.encoder = encoder
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys
        self.decoder = decoder
    }

    static func live() -> RunRecordStore {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return RunRecordStore(
            directory: base.appendingPathComponent("Spatterisle", isDirectory: true),
            suiteName: nil
        )
    }

    func load() -> (record: RunRecord, notice: String?) {
        let backupURL = fileURL.appendingPathExtension("backup")
        if let data = try? Data(contentsOf: fileURL) {
            switch decode(data) {
            case .success(let record):
                return (record, nil)
            case .failure(let error):
                if let backup = try? Data(contentsOf: backupURL), case .success(let record) = decode(backup) {
                    return (record, "Run record was unreadable. Restored the last good copy.")
                }
                return (.empty, "Run record could not be read (\(error.localizedDescription)). Starting from an empty highway.")
            }
        }
        if let data = defaults.data(forKey: Self.defaultsKey), case .success(let record) = decode(data) {
            return (record, nil)
        }
        return (.empty, nil)
    }

    func write(_ record: RunRecord) throws {
        let data: Data
        do {
            data = try encoder.encode(record)
        } catch {
            throw RunRecordStoreError.writeFailed(error.localizedDescription)
        }
        let directory = fileURL.deletingLastPathComponent()
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            throw RunRecordStoreError.writeFailed(error.localizedDescription)
        }
        let backupURL = fileURL.appendingPathExtension("backup")
        if FileManager.default.fileExists(atPath: fileURL.path) {
            do {
                if FileManager.default.fileExists(atPath: backupURL.path) {
                    try FileManager.default.removeItem(at: backupURL)
                }
                try FileManager.default.copyItem(at: fileURL, to: backupURL)
            } catch {
                throw RunRecordStoreError.backupFailed(error.localizedDescription)
            }
        }
        do {
            try data.write(to: fileURL, options: .atomic)
        } catch {
            throw RunRecordStoreError.writeFailed(error.localizedDescription)
        }
        defaults.set(data, forKey: Self.defaultsKey)
    }

    func resetAllData() throws {
        defaults.removeObject(forKey: Self.defaultsKey)
        defaults.removeObject(forKey: Self.demoKey)
        defaults.removeObject(forKey: Self.onboardingKey)
        defaults.removeObject(forKey: Self.hapticsKey)
        let backupURL = fileURL.appendingPathExtension("backup")
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        if FileManager.default.fileExists(atPath: backupURL.path) {
            try FileManager.default.removeItem(at: backupURL)
        }
    }

    /// Simulator only, once. Devices leave the ledger untouched.
    func seedDemoIfNeeded(dayKey: Int) throws -> RunRecord {
        #if targetEnvironment(simulator)
        if defaults.bool(forKey: Self.demoKey) {
            return load().record
        }
        let earlier = DayKey.shifting(dayKey, by: -2)
        let prior = DayKey.shifting(dayKey, by: -1)
        var record = RunRecord.empty

        var earlierChain = Highway.opening(dayKey: earlier, rainBand: .medium)
        for _ in 0..<3 {
            _ = earlierChain.hold(frames: 40, band: .medium)
            _ = earlierChain.release()
            _ = earlierChain.land(verticalSpeed: 8)
        }
        record = record.accepting(earlierChain.exportRun())

        var priorChain = Highway.opening(dayKey: prior, rainBand: .medium)
        _ = priorChain.hold(frames: 2, band: .medium)
        _ = priorChain.release()
        _ = priorChain.hold(frames: 4, band: .medium)
        _ = priorChain.release()
        _ = priorChain.hold(frames: 40, band: .medium)
        _ = priorChain.release()
        _ = priorChain.land(verticalSpeed: 8)
        record = record.accepting(priorChain.exportRun())

        var highway = Highway.opening(dayKey: dayKey, rainBand: .medium)
        _ = highway.hold(frames: 3, band: .medium)
        _ = highway.release()
        _ = highway.hold(frames: 40, band: .medium)
        _ = highway.release()
        _ = highway.land(verticalSpeed: 8)
        _ = highway.hold(frames: 40, band: .medium)
        _ = highway.release()
        _ = highway.land(verticalSpeed: 8)
        record = record.accepting(highway.exportRun())
        try write(record)
        defaults.set(true, forKey: Self.demoKey)
        defaults.set(true, forKey: Self.onboardingKey)
        return record
        #else
        _ = dayKey
        return load().record
        #endif
    }

    func isOnboardingComplete() -> Bool {
        defaults.bool(forKey: Self.onboardingKey)
    }

    func setOnboardingComplete(_ complete: Bool) {
        defaults.set(complete, forKey: Self.onboardingKey)
    }

    func isHapticsEnabled() -> Bool {
        if defaults.object(forKey: Self.hapticsKey) == nil {
            return true
        }
        return defaults.bool(forKey: Self.hapticsKey)
    }

    func setHapticsEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: Self.hapticsKey)
    }

    private func decode(_ data: Data) -> Result<RunRecord, Error> {
        do {
            return .success(try decoder.decode(RunRecord.self, from: data))
        } catch {
            return .failure(error)
        }
    }
}
