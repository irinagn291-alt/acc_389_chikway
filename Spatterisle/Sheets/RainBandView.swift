import SwiftUI

/// The three-speed schedule as stripes, not a second copy of the speeds column.
struct RainBandView: View {
    private let schedule = RainBandSchedule(seed: 1, framesPerBand: 180)

    var body: some View {
        VStack(alignment: .leading, spacing: Chrome.gutter) {
            Text("Cadence")
                .font(TypeScale.title)
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Chrome.gutter)
            Text("Rain changes speed on a fixed cycle. The first stretch is medium, so the first hold charges at once.")
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Chrome.gutter)
            stripe(.slow, height: Chrome.bandThin)
            stripe(.medium, height: Chrome.bandMid)
            stripe(.dash, height: Chrome.bandWide)
                .frame(maxHeight: .infinity)
        }
        .padding(.top, Chrome.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(DesignTokens.bg)
    }

    private func stripe(_ band: RainBand, height: CGFloat) -> some View {
        let sample = schedule.band(atFrame: frame(for: band))
        return HStack {
            Text(title(band))
                .font(TypeScale.headline)
                .foregroundStyle(sample == band ? DesignTokens.bg : DesignTokens.ink)
            Spacer(minLength: Chrome.gap)
            Text(Figures.decimal(band.multiplier, places: 1))
                .font(TypeScale.rail)
                .foregroundStyle(sample == band ? DesignTokens.bg : DesignTokens.accent)
                .layoutPriority(1)
        }
        .padding(.horizontal, Chrome.gutter)
        .frame(maxWidth: .infinity, minHeight: max(height, Chrome.hit), alignment: .leading)
        .background(sample == band ? DesignTokens.accent : DesignTokens.surface)
    }

    private func frame(for band: RainBand) -> Int {
        switch band {
        case .medium: return 0
        case .dash: return 180
        case .slow: return 360
        }
    }

    private func title(_ band: RainBand) -> String {
        switch band {
        case .slow: return "Slow"
        case .medium: return "Medium"
        case .dash: return "Dash"
        }
    }
}
