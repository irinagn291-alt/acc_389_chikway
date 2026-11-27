import SwiftUI

/// Haptics, introduction, erase, and the offline road guide.
struct SettingsView: View {
    var onReplay: () -> Void
    var onHold: () -> Void
    @EnvironmentObject private var desk: HighwayDesk
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showGuide = false
    @State private var confirmErase = false
    @State private var erasing = false
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Chrome.block) {
                Text("Setup")
                    .font(TypeScale.display(displaySize))
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Toggle(
                    "Landing pulse",
                    isOn: Binding(
                        get: { desk.hapticsEnabled },
                        set: { desk.setHapticsEnabled($0) }
                    )
                )
                .tint(DesignTokens.accent)
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.ink)
                .frame(minHeight: Chrome.hit)
                Text(reduceMotion ? "Reduce Motion. On." : "Reduce Motion. Off.")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Show introduction", action: onReplay)
                    .buttonStyle(SoftCardButtonStyle(accentBorder: false))
                Button("Erase saved runs") { confirmErase = true }
                    .buttonStyle(SoftCardButtonStyle(accentBorder: false))
                    .disabled(erasing)
                Button("Road guide") { showGuide = true }
                    .buttonStyle(SoftCardButtonStyle())
                Button("Hold the road", action: onHold)
                    .buttonStyle(SoftCardButtonStyle())
            }
            .padding(Chrome.gutter)
        }
        .background(DesignTokens.bg)
        .sheet(isPresented: $showGuide) {
            NavigationStack {
                List {
                    Section("Hold and release") { Text("Hold to charge a slide. Release when the projected landing reaches the next island.") }
                    Section("Read the rain") { Text("Heavier rain builds charge faster. A brief hold keeps the chicken on its current island.") }
                    Section("Saved runs") { Text("A missed landing ends the run. Your attempts and best chain stay on this device.") }
                }
                .navigationTitle("Road guide")
                .toolbar { Button("Done") { showGuide = false } }
            }
        }
        .alert("Erase saved runs?", isPresented: $confirmErase) {
            Button("Erase", role: .destructive) {
                erasing = true
                desk.resetAllData()
                erasing = false
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Best chain and every saved attempt are removed from this device.")
        }
    }

}
