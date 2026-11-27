import SwiftUI

/// First launch. Skip and Start both write the completion flag. The road stays closed until then.
struct OnboardingView: View {
    var finish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var desk: HighwayDesk
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display
    @State private var index = 0
    @State private var saving = false
    @State private var visible = true

    private let pages: [(image: String, word: String, line: String)] = [
        ("spi_Onboarding1", "ROOST", "A chicken on wet asphalt. Land it on the next pad."),
        ("spi_Onboarding2", "HOLD", "Press the road to charge. Release to slide."),
        ("spi_Onboarding3", "STORM", "Rain has three speeds. Faster rain fills the charge sooner."),
        ("spi_TwistHero", "STAY", "A longer charge makes a longer slide. Miss the pad and the chain ends.")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Chrome.gutter) {
            Text(pageLabel)
                .font(TypeScale.rail)
                .foregroundStyle(DesignTokens.muted)
            Text(pages[index].word)
                .font(TypeScale.display(displaySize))
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(2)
                .opacity(visible ? 1 : 0)
            ZStack {
                RoundedRectangle(cornerRadius: Chrome.card)
                    .fill(DesignTokens.surface)
                Image(pages[index].image)
                    .resizable()
                    .scaledToFit()
                    .padding(Chrome.gutter)
                    .clipped()
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: Chrome.card)
                    .stroke(DesignTokens.muted, lineWidth: Chrome.hairline)
            )
            Text(pages[index].line)
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: Chrome.gap) {
                Button("Skip", action: commit)
                    .buttonStyle(SoftCardButtonStyle(accentBorder: false))
                    .disabled(saving)
                Button(index == pages.count - 1 ? "Start" : "Next", action: advance)
                    .buttonStyle(SoftCardButtonStyle())
                    .disabled(saving)
            }
        }
        .padding(Chrome.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(DesignTokens.bg.ignoresSafeArea())
    }

    private var pageLabel: String {
        let current = Figures.whole(index + 1)
        let total = Figures.whole(pages.count)
        return "Page \(current) of \(total)"
    }

    private func advance() {
        if index == pages.count - 1 {
            commit()
            return
        }
        if reduceMotion {
            index += 1
            return
        }
        withAnimation(.easeOut(duration: Chrome.pressDuration)) {
            visible = false
        }
        Task {
            try? await Task.sleep(nanoseconds: Chrome.flightSlice)
            index += 1
            withAnimation(.easeOut(duration: Chrome.sheetDuration)) {
                visible = true
            }
        }
    }

    private func commit() {
        guard !saving else { return }
        saving = true
        Task {
            await desk.finishOnboarding()
            finish()
        }
    }
}
