import SpriteKit
import SwiftUI
import UIKit

/// Home is the wet road. Hold charges. Release commits the slide. Sheets never replace this scene.
struct HighwayView: View {
    var onOpen: (CoverPage) -> Void

    @EnvironmentObject private var desk: HighwayDesk
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var box = HighwaySceneBox()
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display
    @State private var plates: CGFloat = Chrome.plateEstimate
    @State private var pressing = false
    @State private var frame = 0
    @State private var liveBand: RainBand = .medium
    @State private var flying = false
    @State private var flightProgress: Double = 0
    @State private var flightID: UUID?
    @State private var shortNote = false
    private let schedule = RainBandSchedule(seed: 1, framesPerBand: 180)

    var body: some View {
        GeometryReader { geo in
            let sceneHeight = max(Chrome.sceneMin, geo.size.height - plates)
            let overflow = plates + Chrome.sceneMin > geo.size.height
            Group {
                if overflow {
                    ScrollView { column(sceneHeight: Chrome.sceneMin) }
                } else {
                    column(sceneHeight: sceneHeight)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
        }
        .background(DesignTokens.bg.ignoresSafeArea())
        .onPreferenceChange(PlateSumKey.self) { plates = max($0, Chrome.hit) }
        .task { await clock() }
        .task(id: flightID) { await runFlightIfNeeded() }
        .onAppear { pushScene() }
        .onChange(of: desk.highway) { _, _ in pushScene() }
        .onChange(of: desk.puddles) { _, _ in pushScene() }
        .onDisappear {
            if pressing { releaseHold() }
            if desk.highway.phase == .airborne {
                _ = desk.land(verticalSpeed: Chrome.landSpeed)
            }
        }
    }

    private func column(sceneHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            header
                .measurePlate()
            road
                .frame(height: sceneHeight)
            footer
                .measurePlate()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Chrome.gap) {
            Text(word)
                .font(TypeScale.display(displaySize))
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(2)
            Text(Figures.day(desk.highway.dayKey))
                .font(TypeScale.rail)
                .foregroundStyle(DesignTokens.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Chrome.gutter)
        .padding(.vertical, Chrome.pad)
        .background(DesignTokens.bg)
    }

    private var road: some View {
        SpriteView(scene: box.scene, preferredFramesPerSecond: 60)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(aim)
            .accessibilityHint("Press and hold, then release.")
            .accessibilityAction(named: Text("Charge")) { chargePulse() }
            .accessibilityAction(named: Text("Release")) { releaseHold() }
            .overlay {
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(holdGesture)
            }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: Chrome.gap) {
            if desk.notice != nil {
                FailureOverlay {
                    await desk.retryLoad()
                }
            }
            Text(aim)
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Chrome.gap) {
                cursor
                Text(statusLine)
                    .font(TypeScale.rail)
                    .foregroundStyle(DesignTokens.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            gauge
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(chargeLabel)
            if desk.highway.ended {
                Button("Roost again") {
                    desk.beginFreshRoost()
                    shortNote = false
                }
                .buttonStyle(SoftCardButtonStyle())
            }
            toolRow
        }
        .padding(Chrome.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DesignTokens.bg)
    }

    private var cursor: some View {
        RoundedRectangle(cornerRadius: Chrome.chip)
            .fill(DesignTokens.accent)
            .frame(width: Chrome.gap, height: Chrome.block)
            .accessibilityHidden(true)
    }

    private var gauge: some View {
        let fraction = min(1, desk.highway.wetCharge.value / Chrome.gaugeGoal)
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: Chrome.chip)
                    .fill(DesignTokens.surface)
                RoundedRectangle(cornerRadius: Chrome.chip)
                    .fill(DesignTokens.accent)
                    .frame(width: max(Chrome.chip, geo.size.width * CGFloat(fraction)))
            }
            .overlay(
                RoundedRectangle(cornerRadius: Chrome.chip)
                    .stroke(DesignTokens.muted, lineWidth: Chrome.hairline)
            )
        }
        .frame(height: Chrome.gap)
    }

    private var toolRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            toolButtons
        }
    }

    private var toolButtons: some View {
        HStack(alignment: .center, spacing: Chrome.gap) {
            Button { onOpen(.ledger) } label: {
                HStack(spacing: Chrome.gap) {
                    Image(systemName: "list.bullet").accessibilityHidden(true)
                    Text("Ledger")
                    Text(Figures.whole(attemptCount))
                        .font(TypeScale.rail)
                        .layoutPriority(1)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(ChipButtonStyle())
            .accessibilityLabel("Ledger")

            Button { onOpen(.speeds) } label: {
                HStack(spacing: Chrome.unit) {
                    Image(systemName: "cloud.rain").accessibilityHidden(true)
                    Text("Speeds")
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(ChipButtonStyle())
            .accessibilityLabel("Speeds")

            Button { onOpen(.setup) } label: {
                HStack(spacing: Chrome.unit) {
                    Image(systemName: "gearshape").accessibilityHidden(true)
                    Text("Setup")
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(ChipButtonStyle())
            .accessibilityLabel("Setup")
        }
    }

    private var holdGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                guard !pressing else { return }
                guard !desk.highway.ended, desk.highway.phase != .airborne else { return }
                pressing = true
            }
            .onEnded { _ in
                pressing = false
                releaseHold()
            }
    }

    private var word: String {
        if desk.highway.ended { return "MISS" }
        switch desk.highway.phase {
        case .roosted: return "ROOST"
        case .charging: return "CHARGE"
        case .airborne: return "SLIDE"
        }
    }

    private var aim: String {
        if desk.highway.ended {
            return "Missed the pad. Roost again to start a new chain."
        }
        if shortNote {
            return "Short hold. Still on the pad."
        }
        switch desk.highway.phase {
        case .airborne:
            return "Airborne. A second hold is refused."
        case .roosted where desk.highway.wetCharge.value == 0:
            return "Hold the road. Release to land."
        case .charging, .roosted:
            let charge = desk.highway.wetCharge.value
            if charge < HighwayLaw.minCharge {
                return "Charging. Hold longer to leave the pad."
            }
            let distance = HighwayLaw.jumpDistance(wetCharge: charge)
            if HighwayLaw.padHit(fromIsland: desk.highway.islandIndex, jumpDistance: distance) {
                return "In range. Release to land."
            }
            return "Past the pad. Release was already too long."
        }
    }

    private var chargeLabel: String {
        let value = Figures.decimal(desk.highway.wetCharge.value, places: 1)
        return "Charge \(value)"
    }

    private var statusLine: String {
        let charge = Figures.decimal(desk.highway.wetCharge.value, places: 1)
        let best = Figures.whole(desk.record.bestIslandIndex)
        let pad = Figures.whole(desk.highway.islandIndex)
        return "\(bandName(liveBand))  Charge \(charge)  Pad \(pad)  Best \(best)"
    }

    private var attemptCount: Int {
        desk.record.runs.count + (desk.record.openRun == nil ? 0 : 1)
    }

    private func bandName(_ band: RainBand) -> String {
        switch band {
        case .slow: return "Slow"
        case .medium: return "Medium"
        case .dash: return "Dash"
        }
    }

    private func clock() async {
        while !Task.isCancelled {
            frame += 1
            liveBand = schedule.band(atFrame: frame)
            if pressing, !desk.highway.ended, desk.highway.phase != .airborne {
                let effect = desk.hold(frames: 1, band: liveBand)
                if case .refused = effect {
                    pressing = false
                }
            }
            box.scene.advance()
            pushScene()
            try? await Task.sleep(nanoseconds: Chrome.tickNanoseconds)
        }
    }

    private func pushScene() {
        box.scene.sync(
            model: desk.highway,
            puddles: desk.puddles,
            band: liveBand,
            reduceMotion: reduceMotion,
            flying: flying,
            flightProgress: flightProgress,
            palette: .current
        )
    }

    private func releaseHold() {
        let effect = desk.release()
        switch effect {
        case .airborne:
            flightID = UUID()
        case .shortMark:
            shortNote = true
            Task {
                try? await Task.sleep(nanoseconds: Chrome.noteNanoseconds)
                shortNote = false
            }
        case .refused, .ignored:
            break
        }
    }

    private func chargePulse() {
        guard !desk.highway.ended, desk.highway.phase != .airborne else { return }
        _ = desk.hold(frames: 8, band: liveBand)
    }

    private func runFlightIfNeeded() async {
        guard flightID != nil else { return }
        flying = true
        if reduceMotion {
            flightProgress = 1
            pushScene()
            commitLanding()
            flying = false
            flightProgress = 0
            pushScene()
            return
        }
        let steps = Chrome.flightSteps
        for step in 1...steps {
            if Task.isCancelled { return }
            flightProgress = Double(step) / Double(steps)
            pushScene()
            try? await Task.sleep(nanoseconds: Chrome.flightSlice)
        }
        commitLanding()
        flying = false
        flightProgress = 0
        pushScene()
    }

    private func commitLanding() {
        guard desk.highway.phase == .airborne else { return }
        let effect = desk.land(verticalSpeed: Chrome.landSpeed)
        if case .hop = effect, desk.hapticsEnabled {
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        }
    }
}

@MainActor
final class HighwaySceneBox: ObservableObject {
    let scene = HighwayScene(size: CGSize(width: 390, height: 700))
}
