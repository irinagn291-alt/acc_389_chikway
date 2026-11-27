import SwiftUI

/// Charge-then-roost, in numbers. Longer wet charge makes a longer slide.
struct WetChargeView: View {
    @EnvironmentObject private var desk: HighwayDesk
    private let samples: [Double] = [0, 6, 20, 40, 60]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Chrome.block) {
                Text("Charge")
                    .font(TypeScale.title)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Hold to store charge. Release above the minimum and the chicken leaves the pad.")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                ZStack {
                    RoundedRectangle(cornerRadius: Chrome.card)
                        .fill(DesignTokens.surface)
                    Image("spi_TwistHero")
                        .resizable()
                        .scaledToFit()
                        .padding(Chrome.pad)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity)
                .frame(height: Chrome.bandWide)
                .overlay(
                    RoundedRectangle(cornerRadius: Chrome.card)
                        .stroke(DesignTokens.muted, lineWidth: Chrome.hairline)
                )
                Text(nowCharge)
                    .font(TypeScale.rail)
                    .foregroundStyle(DesignTokens.accent)
                VStack(alignment: .leading, spacing: Chrome.gap) {
                    ForEach(samples, id: \.self) { sample in
                        bar(sample)
                    }
                }
            }
            .padding(Chrome.gutter)
        }
        .background(DesignTokens.bg)
    }

    private var nowCharge: String {
        let value = Figures.decimal(desk.highway.wetCharge.value, places: 1)
        return "Now \(value)"
    }

    private func bar(_ sample: Double) -> some View {
        let distance = HighwayLaw.jumpDistance(wetCharge: sample)
        let width = min(1, distance / HighwayLaw.jumpDistance(wetCharge: 60))
        return VStack(alignment: .leading, spacing: Chrome.unit) {
            HStack {
                Text(Figures.decimal(sample, places: 0))
                    .font(TypeScale.rail)
                    .foregroundStyle(DesignTokens.ink)
                Spacer(minLength: Chrome.gap)
                Text(Figures.decimal(distance, places: 1))
                    .font(TypeScale.rail)
                    .foregroundStyle(DesignTokens.ink)
                    .layoutPriority(1)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Chrome.chip)
                        .fill(DesignTokens.surface)
                    RoundedRectangle(cornerRadius: Chrome.chip)
                        .fill(DesignTokens.accent)
                        .frame(width: max(Chrome.chip, geo.size.width * CGFloat(width)))
                }
            }
            .frame(height: Chrome.gap)
        }
        .frame(minHeight: Chrome.hit)
    }
}
