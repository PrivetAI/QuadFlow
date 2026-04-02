import SwiftUI

struct ArchiveView: View {
    @EnvironmentObject var store: TaskStore

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            VStack(spacing: 0) {
                Text("Archive")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 8)
                    .padding(.bottom, 8)

                statsHeader
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)

                if store.completedTasks.isEmpty {
                    Spacer()
                    Text("No completed tasks yet")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.dimGray)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 6) {
                            ForEach(store.completedTasks.sorted(by: { ($0.completedDate ?? Date()) > ($1.completedDate ?? Date()) })) { task in
                                completedRow(task: task)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.bottom, 16)
                    }
                }
            }
        }
    }

    var statsHeader: some View {
        VStack(spacing: 10) {
            HStack(spacing: 20) {
                statBox(label: "This Week", count: store.completedThisWeek().count)
                statBox(label: "This Month", count: store.completedThisMonth().count)
            }

            HStack(spacing: 12) {
                ForEach(Quadrant.allCases, id: \.self) { q in
                    let count = store.completedTasks.filter { $0.quadrant == q }.count
                    let total = max(store.completedTasks.count, 1)
                    let pct = Double(count) / Double(total)
                    quadrantRing(quadrant: q, pct: pct, count: count)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.electricBlue.opacity(0.2), lineWidth: 1)
                )
        )
    }

    func statBox(label: String, count: Int) -> some View {
        VStack(spacing: 2) {
            Text("\(count)")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Theme.cyan)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }

    func quadrantRing(quadrant: Quadrant, pct: Double, count: Int) -> some View {
        let color = Theme.colorFor(quadrant)
        return VStack(spacing: 4) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.15), lineWidth: 4)
                    .frame(width: 40, height: 40)
                Circle()
                    .trim(from: 0, to: CGFloat(pct))
                    .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))
                Text("\(count)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(color)
            }
            Text(shortName(quadrant))
                .font(.system(size: 8, weight: .medium))
                .foregroundColor(color.opacity(0.7))
        }
    }

    func shortName(_ q: Quadrant) -> String {
        switch q {
        case .doFirst: return "Do"
        case .schedule: return "Sched"
        case .delegate: return "Deleg"
        case .eliminate: return "Elim"
        }
    }

    func completedRow(task: TaskItem) -> some View {
        let color = Theme.colorFor(task.quadrant)
        return HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 3)
                .fill(Theme.lime)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .strikethrough()
                HStack(spacing: 6) {
                    Text(task.quadrant.rawValue)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(color.opacity(0.5))
                    if let d = task.completedDate {
                        Text(formatDate(d))
                            .font(.system(size: 10))
                            .foregroundColor(Theme.lime.opacity(0.5))
                    }
                }
            }
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.cardBg)
        )
    }

    func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        return f.string(from: date)
    }
}
