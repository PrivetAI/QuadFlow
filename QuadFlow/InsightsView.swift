import SwiftUI

struct InsightsView: View {
    @EnvironmentObject var store: TaskStore

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    Text("Insights")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 8)

                    distributionSection
                    trendSection
                    tipsSection
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 20)
            }
        }
    }

    var distributionSection: some View {
        VStack(spacing: 12) {
            Text("TASK DISTRIBUTION")
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(Theme.cyan)

            HStack(spacing: 16) {
                ForEach(Quadrant.allCases, id: \.self) { q in
                    let count = store.tasksFor(q).count
                    let total = max(store.activeTasks.count, 1)
                    let pct = Double(count) / Double(total)
                    distributionRing(quadrant: q, pct: pct, count: count)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.electricBlue.opacity(0.2), lineWidth: 1)
                )
        )
    }

    func distributionRing(quadrant: Quadrant, pct: Double, count: Int) -> some View {
        let color = Theme.colorFor(quadrant)
        return VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.12), lineWidth: 6)
                    .frame(width: 56, height: 56)
                Circle()
                    .trim(from: 0, to: CGFloat(pct))
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))
                    .shadow(color: color.opacity(0.4), radius: 4)
                Text("\(count)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(color)
            }
            Text(quadrant.rawValue)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(color.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    var trendSection: some View {
        let data = store.completedPerDay(last: 7)
        let maxVal = max(data.map(\.1).max() ?? 1, 1)

        return VStack(spacing: 12) {
            Text("7-DAY TREND")
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(Theme.cyan)

            HStack(alignment: .bottom, spacing: 6) {
                ForEach(0..<data.count, id: \.self) { i in
                    let (date, count) = data[i]
                    VStack(spacing: 4) {
                        Text("\(count)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Theme.electricBlue)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Theme.electricBlue, Theme.cyan]),
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(height: max(CGFloat(count) / CGFloat(maxVal) * 80, 4))
                            .shadow(color: Theme.electricBlue.opacity(0.3), radius: 3)

                        Text(dayLabel(date))
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 120)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.electricBlue.opacity(0.2), lineWidth: 1)
                )
        )
    }

    func dayLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f.string(from: date)
    }

    var tipsSection: some View {
        let doFirstCount = store.tasksFor(.doFirst).count
        let totalActive = store.activeTasks.count
        var tips: [String] = []

        if doFirstCount > 3 {
            tips.append("You have \(doFirstCount) urgent tasks. Consider moving some to Schedule to reduce pressure.")
        }
        if store.tasksFor(.eliminate).count > 2 {
            tips.append("Multiple tasks in Eliminate. Consider deleting them to reduce clutter.")
        }
        if totalActive == 0 {
            tips.append("No active tasks! Add some tasks to get started with prioritization.")
        }
        if doFirstCount == 0 && totalActive > 0 {
            tips.append("Great job keeping your urgent tasks clear!")
        }
        if tips.isEmpty {
            tips.append("Your task distribution looks balanced. Keep it up!")
        }

        return VStack(alignment: .leading, spacing: 10) {
            Text("TIPS")
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(Theme.cyan)

            ForEach(tips, id: \.self) { tip in
                HStack(alignment: .top, spacing: 8) {
                    DiamondShape()
                        .fill(Theme.violet)
                        .frame(width: 8, height: 8)
                        .padding(.top, 4)
                    Text(tip)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.violet.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}
