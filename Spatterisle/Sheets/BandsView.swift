import SwiftUI

/// Rain speeds in one column. The live title sits on a full-width plate so the word stays whole.
struct BandsView: View {
    @EnvironmentObject private var desk: HighwayDesk
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display
    @State private var picked: RainBand = .medium

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Chrome.block) {
                Text("Speeds")
                    .font(TypeScale.title)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Faster rain fills the charge sooner. Compare one hold of the same length.")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                hero
                ForEach(RainBand.allCases, id: \.self) { band in
                    Button {
                        picked = band
                    } label: {
                        speedRow(band)
                            .contentShape(RoundedRectangle(cornerRadius: Chrome.card))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(title(band))
                }
            }
            .padding(Chrome.gutter)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(DesignTokens.bg)
        .onAppear { picked = desk.highway.rainBand }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: Chrome.gap) {
            Text("Now")
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.bg)
            Text(title(picked))
                .font(TypeScale.display(displaySize))
                .foregroundStyle(DesignTokens.bg)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(Figures.decimal(picked.multiplier, places: 1))
                .font(TypeScale.rail)
                .foregroundStyle(DesignTokens.bg)
        }
        .padding(Chrome.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DesignTokens.accent)
        .clipShape(RoundedRectangle(cornerRadius: Chrome.card))
    }

    private func speedRow(_ band: RainBand) -> some View {
        let charge = WetCharge(0).accumulated(frames: 20, band: band, baseRate: HighwayLaw.baseRate)
        let distance = HighwayLaw.jumpDistance(wetCharge: charge.value)
        let chargeText = Figures.decimal(charge.value, places: 1)
        let slideText = Figures.decimal(distance, places: 1)
        let live = band == picked
        return VStack(alignment: .leading, spacing: Chrome.unit) {
            HStack {
                Text(title(band))
                    .font(TypeScale.headline)
                    .foregroundStyle(DesignTokens.ink)
                    .lineLimit(1)
                Spacer(minLength: Chrome.gap)
                Text(Figures.decimal(band.multiplier, places: 1))
                    .font(TypeScale.rail)
                    .foregroundStyle(DesignTokens.accent)
                    .layoutPriority(1)
            }
            Text("Charge \(chargeText)  Slide \(slideText)")
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Chrome.pad)
        .frame(maxWidth: .infinity, minHeight: Chrome.hit, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Chrome.card)
                .fill(DesignTokens.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Chrome.card)
                .stroke(live ? DesignTokens.accent : DesignTokens.muted, lineWidth: Chrome.hairline)
        )
    }

    private func title(_ band: RainBand) -> String {
        switch band {
        case .slow: return "Slow"
        case .medium: return "Medium"
        case .dash: return "Dash"
        }
    }
}
