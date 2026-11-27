import SwiftUI

/// Misses that ended a chain.
struct PlungeMarkView: View {
    @EnvironmentObject private var desk: HighwayDesk
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display

    var body: some View {
        let marks = collected
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Chrome.gutter) {
                    Text("Misses")
                        .font(TypeScale.title)
                        .foregroundStyle(DesignTokens.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("A release that misses the pad ends the chain. The best pad stays saved.")
                        .font(TypeScale.body)
                        .foregroundStyle(DesignTokens.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if marks.isEmpty {
                        Text("No miss is saved.")
                            .font(TypeScale.caption)
                            .foregroundStyle(DesignTokens.muted)
                    } else {
                        ForEach(marks) { mark in
                            HStack {
                                Text(Figures.day(mark.dayKey))
                                    .font(TypeScale.body)
                                    .foregroundStyle(DesignTokens.ink)
                                    .lineLimit(1)
                                Spacer(minLength: Chrome.gap)
                                Text(Figures.decimal(mark.jumpDistance, places: 1))
                                    .font(TypeScale.rail)
                                    .foregroundStyle(DesignTokens.ink)
                                    .layoutPriority(1)
                            }
                            .frame(minHeight: Chrome.hit)
                        }
                    }
                }
                .padding(Chrome.gutter)
            }
            VStack(alignment: .leading, spacing: Chrome.gap) {
                Text("Saved misses")
                    .font(TypeScale.caption)
                    .foregroundStyle(DesignTokens.bg)
                Text(Figures.whole(marks.count))
                    .font(TypeScale.display(displaySize))
                    .foregroundStyle(DesignTokens.bg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Chrome.gutter)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DesignTokens.accent)
        }
        .background(DesignTokens.bg)
    }

    private var collected: [PlungeMark] {
        desk.record.runs.compactMap(\.plungeMark)
    }
}
