import SwiftUI

/// Landings written when a release meets the next pad.
struct HopMarkView: View {
    @EnvironmentObject private var desk: HighwayDesk
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display

    var body: some View {
        let marks = collected
        ScrollView {
            VStack(alignment: .leading, spacing: Chrome.gutter) {
                HStack(alignment: .top, spacing: Chrome.gutter) {
                    VStack(alignment: .leading, spacing: Chrome.gap) {
                        Text("Landings")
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
                    .clipShape(RoundedRectangle(cornerRadius: Chrome.card))
                    Image("spi_ChickenSprite")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Chrome.bandMid, height: Chrome.bandMid)
                        .padding(Chrome.pad)
                        .paperCard()
                        .accessibilityHidden(true)
                }
                if marks.isEmpty {
                    Text("No landing is saved yet. Release in range of the next pad.")
                        .font(TypeScale.body)
                        .foregroundStyle(DesignTokens.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(spacing: 0) {
                        ForEach(marks) { mark in
                            HStack {
                                Text(Figures.day(mark.dayKey))
                                    .font(TypeScale.body)
                                    .foregroundStyle(DesignTokens.ink)
                                    .lineLimit(1)
                                Spacer(minLength: Chrome.gap)
                                Text(Figures.whole(mark.islandIndex))
                                    .font(TypeScale.rail)
                                    .foregroundStyle(DesignTokens.accent)
                                    .layoutPriority(1)
                            }
                            .padding(Chrome.pad)
                            .frame(minHeight: Chrome.hit)
                        }
                    }
                    .paperCard()
                }
            }
            .padding(Chrome.gutter)
        }
        .background(DesignTokens.bg)
    }

    private var collected: [HopMark] {
        var marks = desk.record.runs.flatMap(\.hopMarks)
        if let open = desk.record.openRun {
            marks.append(contentsOf: open.hopMarks)
        }
        return marks
    }
}
