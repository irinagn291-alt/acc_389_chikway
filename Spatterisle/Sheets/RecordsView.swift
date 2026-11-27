import SwiftUI

/// Persisted chains. A clear ledger is a full page, not a blank row.
struct RecordsView: View {
    var onHold: () -> Void
    @EnvironmentObject private var desk: HighwayDesk
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display

    var body: some View {
        let attempts = listed
        Group {
            if attempts.isEmpty {
                FogView(onHold: onHold)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: Chrome.gutter) {
                        if desk.notice != nil {
                            FailureOverlay { await desk.retryLoad() }
                        }
                        VStack(alignment: .leading, spacing: Chrome.gap) {
                            Text("Best pad")
                                .font(TypeScale.caption)
                                .foregroundStyle(DesignTokens.bg)
                            Text(Figures.whole(desk.record.bestIslandIndex))
                                .font(TypeScale.display(displaySize))
                                .foregroundStyle(DesignTokens.bg)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(Figures.day(desk.highway.dayKey))
                                .font(TypeScale.rail)
                                .foregroundStyle(DesignTokens.bg)
                        }
                        .padding(Chrome.gutter)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(DesignTokens.accent)
                        .clipShape(RoundedRectangle(cornerRadius: Chrome.card))
                        VStack(spacing: 0) {
                            ForEach(attempts) { run in
                                attemptRow(run)
                                Rectangle()
                                    .fill(DesignTokens.muted)
                                    .frame(height: Chrome.hairline)
                            }
                        }
                        .paperCard()
                    }
                    .padding(Chrome.gutter)
                }
                .background(DesignTokens.bg)
            }
        }
    }

    private var listed: [Run] {
        var items = desk.record.runs
        if let open = desk.record.openRun {
            items.append(open)
        }
        return items
    }

    private func attemptRow(_ run: Run) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Chrome.gap) {
            VStack(alignment: .leading, spacing: Chrome.unit) {
                Text(Figures.day(run.dayKey))
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.ink)
                    .lineLimit(1)
                Text(run.ended ? "Ended" : "Open")
                    .font(TypeScale.caption)
                    .foregroundStyle(DesignTokens.muted)
            }
            Spacer(minLength: Chrome.gap)
            Text(Figures.whole(run.islandIndex))
                .font(TypeScale.rail)
                .foregroundStyle(DesignTokens.ink)
                .layoutPriority(1)
        }
        .padding(Chrome.pad)
        .frame(minHeight: Chrome.hit)
    }
}
