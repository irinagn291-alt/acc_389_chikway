import SwiftUI
import UIKit

/// Spacing, radii, type, and press motion. Views reach tokens only through here and `DesignTokens`.
enum Chrome {
    static let unit: CGFloat = 4
    static let gap: CGFloat = 8
    static let pad: CGFloat = 12
    static let gutter: CGFloat = 16
    static let block: CGFloat = 24
    static let section: CGFloat = 32
    static let hero: CGFloat = 48
    static let display: CGFloat = 56
    static let sceneMin: CGFloat = 160
    static let plateEstimate: CGFloat = 256
    static let bandThin: CGFloat = 48
    static let bandMid: CGFloat = 96
    static let bandWide: CGFloat = 144
    static let hit: CGFloat = 44
    static let hairline: CGFloat = 1
    static let card: CGFloat = 4
    static let chip: CGFloat = 2
    static let pressScale: CGFloat = 0.97
    static let sheetScale: CGFloat = 0.96
    static let pressDuration: Double = 0.16
    static let sheetDuration: Double = 0.22
    static let disabledOpacity: Double = 0.4
    static let pressedOpacity: Double = 0.72
    static let roadFraction: CGFloat = 0.36
    static let skyFraction: CGFloat = 0.58
    static let cameraAnchor: CGFloat = 0.28
    static let laneSpans: Double = 2.6
    static let rainSlow: CGFloat = 4
    static let rainMedium: CGFloat = 8
    static let rainDash: CGFloat = 16
    static let flightSteps: Int = 20
    static let flightSlice: UInt64 = 12_000_000
    static let tickNanoseconds: UInt64 = 16_666_667
    static let noteNanoseconds: UInt64 = 700_000_000
    static let landSpeed: Double = 12
    static let gaugeGoal: Double = 60
}

/// Six type steps. Display is SF Pro Rounded. The rail step is the monospaced figure pairing.
enum TypeScale {
    static let family = DesignTokens.fontFamily

    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static let title = Font.system(.title, design: .rounded).weight(.semibold)
    static let headline = Font.system(.title3, design: .rounded).weight(.medium)
    static let body = Font.system(.body, design: .rounded)
    static let rail = Font.system(.subheadline, design: .monospaced).monospacedDigit().weight(.medium)
    static let caption = Font.system(.caption, design: .rounded)
}

/// Locale-aware figures. Stored values stay precise. Only the string shown to the player is rounded.
enum Figures {
    static func decimal(_ value: Double, places: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = places
        return formatter.string(from: NSNumber(value: value)) ?? "unknown"
    }

    static func whole(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "unknown"
    }

    static func day(_ key: Int) -> String {
        let year = key / 10_000
        let month = (key / 100) % 100
        let day = key % 100
        var parts = DateComponents()
        parts.year = year
        parts.month = month
        parts.day = day
        guard let date = Calendar.current.date(from: parts) else { return "unknown" }
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = .current
        formatter.timeZone = Calendar.current.timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

struct SceneInk {
    var bg: UIColor
    var surface: UIColor
    var ink: UIColor
    var accent: UIColor
    var muted: UIColor

    @MainActor static var current: SceneInk {
        SceneInk(
            bg: UIColor(DesignTokens.bg),
            surface: UIColor(DesignTokens.surface),
            ink: UIColor(DesignTokens.ink),
            accent: UIColor(DesignTokens.accent),
            muted: UIColor(DesignTokens.muted)
        )
    }
}

struct PlateSumKey: PreferenceKey {
    static var defaultValue: CGFloat { 0 }
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value += nextValue()
    }
}

extension View {
    func paperCard() -> some View {
        background(
            RoundedRectangle(cornerRadius: Chrome.card)
                .fill(DesignTokens.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Chrome.card)
                .stroke(DesignTokens.muted, lineWidth: Chrome.hairline)
        )
    }

    func paperChip() -> some View {
        background(
            RoundedRectangle(cornerRadius: Chrome.chip)
                .fill(DesignTokens.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Chrome.chip)
                .stroke(DesignTokens.muted, lineWidth: Chrome.hairline)
        )
    }

    func measurePlate() -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: PlateSumKey.self, value: proxy.size.height)
            }
        }
    }
}

/// Soft card. Accent hairline marks the live verb. Delete stays on the quiet hairline.
struct SoftCardButtonStyle: ButtonStyle {
    var accentBorder: Bool = true
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(TypeScale.body)
            .foregroundStyle(isEnabled ? DesignTokens.ink : DesignTokens.muted)
            .frame(maxWidth: .infinity, minHeight: Chrome.hit)
            .padding(.horizontal, Chrome.pad)
            .background(
                RoundedRectangle(cornerRadius: Chrome.card)
                    .fill(DesignTokens.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Chrome.card)
                    .stroke(border, lineWidth: Chrome.hairline)
            )
            .contentShape(RoundedRectangle(cornerRadius: Chrome.card))
            .scaleEffect(pressScale(configuration.isPressed))
            .opacity(faceOpacity(configuration.isPressed))
            .animation(.easeOut(duration: Chrome.pressDuration), value: configuration.isPressed)
    }

    private var border: Color {
        guard isEnabled else { return DesignTokens.muted }
        return accentBorder ? DesignTokens.accent : DesignTokens.muted
    }

    private func pressScale(_ pressed: Bool) -> CGFloat {
        if reduceMotion || !isEnabled || !pressed { return 1 }
        return Chrome.pressScale
    }

    private func faceOpacity(_ pressed: Bool) -> Double {
        if !isEnabled { return Chrome.disabledOpacity }
        if pressed && reduceMotion { return Chrome.pressedOpacity }
        return 1
    }
}

/// Small control. Same hairline and the chip radius, not a second elevation.
struct ChipButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(TypeScale.caption)
            .foregroundStyle(isEnabled ? DesignTokens.ink : DesignTokens.muted)
            .frame(minHeight: Chrome.hit)
            .padding(.horizontal, Chrome.pad)
            .background(
                RoundedRectangle(cornerRadius: Chrome.chip)
                    .fill(DesignTokens.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Chrome.chip)
                    .stroke(DesignTokens.muted, lineWidth: Chrome.hairline)
            )
            .contentShape(RoundedRectangle(cornerRadius: Chrome.chip))
            .scaleEffect(pressScale(configuration.isPressed))
            .opacity(faceOpacity(configuration.isPressed))
            .animation(.easeOut(duration: Chrome.pressDuration), value: configuration.isPressed)
    }

    private func pressScale(_ pressed: Bool) -> CGFloat {
        if reduceMotion || !isEnabled || !pressed { return 1 }
        return Chrome.pressScale
    }

    private func faceOpacity(_ pressed: Bool) -> Double {
        if !isEnabled { return Chrome.disabledOpacity }
        if pressed && reduceMotion { return Chrome.pressedOpacity }
        return 1
    }
}

/// Save failure with a way forward. Not a second visual kit.
struct FailureOverlay: View {
    var retry: () async -> Void
    @State private var busy = false

    var body: some View {
        VStack(alignment: .leading, spacing: Chrome.gap) {
            Text("Saved attempts could not be read. Try again.")
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button("Retry") {
                busy = true
                Task {
                    await retry()
                    busy = false
                }
            }
            .buttonStyle(SoftCardButtonStyle())
            .disabled(busy)
        }
        .padding(Chrome.pad)
        .paperCard()
    }
}
