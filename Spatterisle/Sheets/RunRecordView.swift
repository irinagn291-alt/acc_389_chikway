import SwiftUI

/// Best pad by calendar day. Each day is a full-width row with a unit and a tap.
struct RunRecordView: View {
    @EnvironmentObject private var desk: HighwayDesk
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display
    @State private var picked: Int?

    var body: some View {
        let days = desk.record.bestByDay.keys.sorted()
        let focus = picked ?? days.last
        ScrollView {
            VStack(alignment: .leading, spacing: Chrome.block) {
                Text("Archive")
                    .font(TypeScale.title)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Best pad kept for each day the chain moved.")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let focus {
                    hero(day: focus)
                }
                ForEach(days, id: \.self) { key in
                    Button {
                        picked = key
                    } label: {
                        dayRow(key, live: key == focus)
                            .contentShape(RoundedRectangle(cornerRadius: Chrome.card))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(dayLabel(key))
                }
                Button("Show the best day") {
                    picked = bestDay(in: days)
                }
                .buttonStyle(SoftCardButtonStyle())
            }
            .padding(Chrome.gutter)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(DesignTokens.bg)
    }

    private func hero(day: Int) -> some View {
        let pads = desk.record.bestByDay[day] ?? 0
        let dayText = Figures.day(day)
        return VStack(alignment: .leading, spacing: Chrome.gap) {
            Text("Best pad")
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.bg)
            Text(Figures.whole(pads))
                .font(TypeScale.display(displaySize))
                .foregroundStyle(DesignTokens.bg)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("\(dayText)  ·  pads")
                .font(TypeScale.rail)
                .foregroundStyle(DesignTokens.bg)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(Chrome.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DesignTokens.accent)
        .clipShape(RoundedRectangle(cornerRadius: Chrome.card))
    }

    private func dayRow(_ key: Int, live: Bool) -> some View {
        let pads = desk.record.bestByDay[key] ?? 0
        let padText = Figures.whole(pads)
        return HStack(alignment: .firstTextBaseline, spacing: Chrome.gap) {
            VStack(alignment: .leading, spacing: Chrome.unit) {
                Text(Figures.day(key))
                    .font(TypeScale.headline)
                    .foregroundStyle(DesignTokens.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text("Best pad")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.muted)
            }
            Spacer(minLength: Chrome.gap)
            Text("\(padText) pads")
                .font(TypeScale.rail)
                .foregroundStyle(DesignTokens.ink)
                .layoutPriority(1)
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

    private func dayLabel(_ key: Int) -> String {
        let day = Figures.day(key)
        return "Best pad \(day)"
    }

    private func bestDay(in days: [Int]) -> Int? {
        days.max { lhs, rhs in
            (desk.record.bestByDay[lhs] ?? 0) < (desk.record.bestByDay[rhs] ?? 0)
        }
    }
}
