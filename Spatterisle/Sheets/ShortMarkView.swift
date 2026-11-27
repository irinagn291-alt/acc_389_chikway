import SwiftUI

/// Under-charged releases compared with the minimum that leaves the pad.
struct ShortMarkView: View {
    @EnvironmentObject private var desk: HighwayDesk
    @ScaledMetric(relativeTo: .largeTitle) private var displaySize = Chrome.display
    @State private var frames = 2

    private let samples = [2, 4, 8]

    var body: some View {
        let marks = collected
        let charge = sampleCharge
        ScrollView {
            VStack(alignment: .leading, spacing: Chrome.block) {
                Text("Short holds")
                    .font(TypeScale.title)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("A release under the minimum stays on the pad. Compare a hold length.")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.ink)
                    .fixedSize(horizontal: false, vertical: true)
                comparison(charge: charge)
                ForEach(samples, id: \.self) { sample in
                    Button {
                        frames = sample
                    } label: {
                        sampleRow(sample)
                            .contentShape(RoundedRectangle(cornerRadius: Chrome.card))
                    }
                    .buttonStyle(.plain)
                }
                if !marks.isEmpty {
                    Text("Saved short holds")
                        .font(TypeScale.headline)
                        .foregroundStyle(DesignTokens.ink)
                    ForEach(marks.prefix(6)) { mark in
                        Button {
                            frames = nearestSample(mark.wetCharge)
                        } label: {
                            markRow(mark)
                                .contentShape(RoundedRectangle(cornerRadius: Chrome.card))
                        }
                        .buttonStyle(.plain)
                    }
                }
                Button("Compare this hold") {
                    advanceSample()
                }
                .buttonStyle(SoftCardButtonStyle())
            }
            .padding(Chrome.gutter)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(DesignTokens.bg)
    }

    private var sampleCharge: Double {
        WetCharge(0)
            .accumulated(frames: frames, band: .medium, baseRate: HighwayLaw.baseRate)
            .value
    }

    private func comparison(charge: Double) -> some View {
        let under = charge < HighwayLaw.minCharge
        let minimum = Figures.decimal(HighwayLaw.minCharge, places: 0)
        return VStack(alignment: .leading, spacing: Chrome.gap) {
            Text(under ? "Stays on the pad" : "Leaves the pad")
                .font(TypeScale.body)
                .foregroundStyle(DesignTokens.bg)
            Text(Figures.decimal(charge, places: 1))
                .font(TypeScale.display(displaySize))
                .foregroundStyle(DesignTokens.bg)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("charge  ·  minimum \(minimum)")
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

    private func sampleRow(_ sample: Int) -> some View {
        let charge = WetCharge(0)
            .accumulated(frames: sample, band: .medium, baseRate: HighwayLaw.baseRate)
            .value
        let under = charge < HighwayLaw.minCharge
        return HStack(alignment: .firstTextBaseline, spacing: Chrome.gap) {
            VStack(alignment: .leading, spacing: Chrome.unit) {
                Text("\(sample) frames")
                    .font(TypeScale.headline)
                    .foregroundStyle(DesignTokens.ink)
                    .lineLimit(1)
                Text(under ? "Under the minimum" : "Clears the minimum")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: Chrome.gap)
            Text(Figures.decimal(charge, places: 1))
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
                .stroke(sample == frames ? DesignTokens.accent : DesignTokens.muted, lineWidth: Chrome.hairline)
        )
    }

    private func markRow(_ mark: ShortMark) -> some View {
        let chargeText = Figures.decimal(mark.wetCharge, places: 1)
        return HStack(alignment: .firstTextBaseline, spacing: Chrome.gap) {
            VStack(alignment: .leading, spacing: Chrome.unit) {
                Text(Figures.day(mark.dayKey))
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.ink)
                    .lineLimit(1)
                Text("Saved short hold")
                    .font(TypeScale.body)
                    .foregroundStyle(DesignTokens.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: Chrome.gap)
            Text("\(chargeText) charge")
                .font(TypeScale.rail)
                .foregroundStyle(DesignTokens.ink)
                .layoutPriority(1)
        }
        .padding(Chrome.pad)
        .frame(maxWidth: .infinity, minHeight: Chrome.hit, alignment: .leading)
        .paperCard()
    }

    private func advanceSample() {
        guard let index = samples.firstIndex(of: frames) else {
            frames = samples[0]
            return
        }
        frames = samples[(index + 1) % samples.count]
    }

    private func nearestSample(_ charge: Double) -> Int {
        samples.min { lhs, rhs in
            let left = abs(sampleValue(lhs) - charge)
            let right = abs(sampleValue(rhs) - charge)
            return left < right
        } ?? samples[0]
    }

    private func sampleValue(_ sample: Int) -> Double {
        WetCharge(0)
            .accumulated(frames: sample, band: .medium, baseRate: HighwayLaw.baseRate)
            .value
    }

    private var collected: [ShortMark] {
        var marks = desk.record.runs.flatMap(\.shortMarks)
        if let open = desk.record.openRun {
            marks.append(contentsOf: open.shortMarks)
        }
        return marks
    }
}
