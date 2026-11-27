import SwiftUI

/// Launch keys are not tabs. `-ReviewScreen` is read once, after onboarding, via `ReviewLaunch.screen`.
enum CoverPage: String, Identifiable {
    case ledger
    case speeds
    case charge
    case landings
    case shorts
    case misses
    case cadence
    case archive
    case setup

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ledger: return "Ledger"
        case .speeds: return "Speeds"
        case .charge: return "Charge"
        case .landings: return "Landings"
        case .shorts: return "Short holds"
        case .misses: return "Misses"
        case .cadence: return "Cadence"
        case .archive: return "Archive"
        case .setup: return "Setup"
        }
    }

    static func matching(_ key: String?) -> CoverPage? {
        switch key {
        case "log", "history": return .ledger
        case "goals": return .speeds
        case "bands": return .speeds
        case "wetcharge": return .charge
        case "hopmark": return .landings
        case "shortmark": return .shorts
        case "plungemark": return .misses
        case "rainband": return .cadence
        case "records", "runrecord": return .archive
        case "settings": return .setup
        case "fog": return .ledger
        default: return nil
        }
    }
}

struct PresentedSheetOverlay<Content: View>: View {
    let title: String
    var onClose: (() -> Void)?
    @ViewBuilder var content: () -> Content
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        NavigationStack {
            content()
                .background(DesignTokens.bg)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            if let onClose {
                                onClose()
                            } else {
                                dismiss()
                            }
                        } label: {
                            Label("Close", systemImage: "xmark")
                                .frame(minWidth: Chrome.hit, minHeight: Chrome.hit)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Close")
                    }
                }
                .toolbarBackground(DesignTokens.surface, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .scaleEffect(reduceMotion ? 1 : (shown ? 1 : Chrome.sheetScale))
                .opacity(shown ? 1 : 0)
                .onAppear {
                    withAnimation(.easeOut(duration: Chrome.sheetDuration)) {
                        shown = true
                    }
                }
        }
        .tint(DesignTokens.ink)
    }
}

struct PlayRoot: View {
    @Binding var review: CoverPage?
    var onReplay: () -> Void
    @State private var sheet: CoverPage?

    var body: some View {
        Group {
            if let review {
                PresentedSheetOverlay(title: review.title, onClose: { self.review = nil }) {
                    destination(review) {
                        self.review = nil
                    }
                }
            } else {
                HighwayView { sheet = $0 }
                    .sheet(item: $sheet) { page in
                        PresentedSheetOverlay(title: page.title, onClose: nil) {
                            destination(page) { sheet = nil }
                        }
                        .presentationBackground(DesignTokens.bg)
                    }
            }
        }
    }

    @ViewBuilder
    private func destination(_ page: CoverPage, close: @escaping () -> Void) -> some View {
        switch page {
        case .ledger:
            RecordsView(onHold: close)
        case .speeds:
            BandsView()
        case .charge:
            WetChargeView()
        case .landings:
            HopMarkView()
        case .shorts:
            ShortMarkView()
        case .misses:
            PlungeMarkView()
        case .cadence:
            RainBandView()
        case .archive:
            RunRecordView()
        case .setup:
            SettingsView(onReplay: onReplay, onHold: close)
        }
    }
}
