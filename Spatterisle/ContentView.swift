import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var desk: HighwayDesk
    @Environment(\.scenePhase) private var scenePhase
    @State private var showSpinner = false
    @State private var gate: Gate = .loading
    @State private var review: CoverPage?
    @State private var didRoute = false

    private enum Gate {
        case loading
        case onboard
        case play
    }

    var body: some View {
        ZStack {
            DesignTokens.bg.ignoresSafeArea()
            switch gate {
            case .loading:
                loading
            case .onboard:
                OnboardingView {
                    gate = .play
                    routeReview()
                }
            case .play:
                PlayRoot(review: $review) {
                    review = nil
                    desk.replayOnboarding()
                }
            }
            if showSpinner {
                ProgressView()
                    .tint(DesignTokens.accent)
                    .frame(width: Chrome.hit, height: Chrome.hit)
            }
        }
        .foregroundStyle(DesignTokens.ink)
        .task { await boot() }
        .onChange(of: desk.onboardingDone) { _, done in
            guard gate != .loading else { return }
            gate = done ? .play : .onboard
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                desk.alignDayIfIdle()
            }
        }
    }

    private var loading: some View {
        VStack(alignment: .leading, spacing: Chrome.gutter) {
            Text("ROOST")
                .font(TypeScale.display(Chrome.display))
                .foregroundStyle(DesignTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
            RoundedRectangle(cornerRadius: Chrome.card)
                .fill(DesignTokens.surface)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .redacted(reason: .placeholder)
            RoundedRectangle(cornerRadius: Chrome.card)
                .fill(DesignTokens.surface)
                .frame(height: Chrome.bandMid)
                .redacted(reason: .placeholder)
        }
        .padding(Chrome.gutter)
    }

    private func boot() async {
        let spinner = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 150_000_000)
            showSpinner = true
        }
        await desk.bootstrap()
        spinner.cancel()
        showSpinner = false
        if desk.onboardingDone {
            gate = .play
            routeReview()
        } else {
            gate = .onboard
        }
    }

    /// Once, after onboarding. `ReviewLaunch.screen` reads ProcessInfo.
    private func routeReview() {
        guard !didRoute else { return }
        didRoute = true
        review = CoverPage.matching(ReviewLaunch.screen)
    }
}

#Preview {
    ContentView()
        .environmentObject(HighwayDesk(store: .live()))
}
