import SwiftUI

enum SortMode: String, CaseIterable {
    case dateAdded = "Date Added"
    case deadline = "Deadline"
    case alphabetical = "A-Z"
}

struct ListView: View {
    @EnvironmentObject var store: TaskStore
    @State private var filter: Quadrant? = nil
    @State private var sortMode: SortMode = .dateAdded

    var filteredTasks: [TaskItem] {
        var tasks = store.activeTasks
        if let f = filter {
            tasks = tasks.filter { $0.quadrant == f }
        }
        switch sortMode {
        case .dateAdded:
            tasks.sort { $0.dateAdded > $1.dateAdded }
        case .deadline:
            tasks.sort {
                ($0.deadline ?? Date.distantFuture) < ($1.deadline ?? Date.distantFuture)
            }
        case .alphabetical:
            tasks.sort { $0.title.lowercased() < $1.title.lowercased() }
        }
        return tasks
    }

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            VStack(spacing: 0) {
                Text("All Tasks")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 8)
                    .padding(.bottom, 8)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterButton(label: "All", quadrant: nil)
                        ForEach(Quadrant.allCases, id: \.self) { q in
                            filterButton(label: q.rawValue, quadrant: q)
                        }
                    }
                    .padding(.horizontal, 12)
                }
                .padding(.bottom, 6)

                HStack(spacing: 8) {
                    ForEach(SortMode.allCases, id: \.self) { mode in
                        Button(action: { sortMode = mode }) {
                            Text(mode.rawValue)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(sortMode == mode ? .white : Theme.cyan.opacity(0.6))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(sortMode == mode ? Theme.violet.opacity(0.5) : Theme.cardBg)
                                )
                        }
                    }
                }
                .padding(.bottom, 8)

                if filteredTasks.isEmpty {
                    Spacer()
                    Text("No tasks yet")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.dimGray)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 6) {
                            ForEach(filteredTasks) { task in
                                taskRow(task: task)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.bottom, 16)
                    }
                }
            }
        }
    }

    func filterButton(label: String, quadrant: Quadrant?) -> some View {
        let isActive = filter == quadrant
        let color = quadrant.map { Theme.colorFor($0) } ?? Theme.electricBlue
        return Button(action: { filter = quadrant }) {
            Text(label)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(isActive ? .white : color)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isActive ? color.opacity(0.5) : Theme.cardBg)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        }
    }

    func taskRow(task: TaskItem) -> some View {
        let color = Theme.colorFor(task.quadrant)
        return HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                HStack(spacing: 6) {
                    Text(task.quadrant.rawValue)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(color)
                    if let d = task.deadline {
                        Text(formatDate(d))
                            .font(.system(size: 10))
                            .foregroundColor(Theme.cyan.opacity(0.6))
                    }
                }
            }
            Spacer()

            Button(action: { store.completeTask(task.id) }) {
                ZStack {
                    Circle()
                        .stroke(Theme.lime, lineWidth: 1.5)
                        .frame(width: 26, height: 26)
                    CheckmarkShape()
                        .stroke(Theme.lime.opacity(0.3), lineWidth: 1.5)
                        .frame(width: 12, height: 12)
                }
            }

            Button(action: { store.deleteTask(task.id) }) {
                ZStack {
                    Circle()
                        .stroke(Theme.magenta, lineWidth: 1.5)
                        .frame(width: 26, height: 26)
                    XShape()
                        .stroke(Theme.magenta.opacity(0.6), lineWidth: 1.5)
                        .frame(width: 10, height: 10)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.15), lineWidth: 0.5)
                )
        )
    }

    func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        return f.string(from: date)
    }
}

struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX * 0.8, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return p
    }
}

struct XShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return p
    }
}
