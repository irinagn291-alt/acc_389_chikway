import SwiftUI

/// Full-page clear ledger. The hold CTA returns the player to the road.
struct FogView: View {
    var onHold: () -> Void
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display

    var body: some View {
        VStack(alignment: .leading, spacing: Chrome.block) {
            Text("Clear")
                .font(TypeScale.display(displaySize))
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
            ZStack {
                RoundedRectangle(cornerRadius: Chrome.card)
                    .fill(DesignTokens.surface)
                Image("spi_EmptyHome")
                    .resizable()
                    .scaledToFit()
                    .padding(Chrome.gutter)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: Chrome.card)
                    .stroke(DesignTokens.muted, lineWidth: Chrome.hairline)
            )
            Text("No chain is saved yet. Hold the road to start one.")
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button("Hold the road", action: onHold)
                .buttonStyle(SoftCardButtonStyle())
        }
        .padding(Chrome.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(DesignTokens.bg)
    }
}
