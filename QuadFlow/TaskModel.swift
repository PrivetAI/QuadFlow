import Foundation

enum Quadrant: String, Codable, CaseIterable {
    case doFirst = "Do First"
    case schedule = "Schedule"
    case delegate = "Delegate"
    case eliminate = "Eliminate"
}

struct TaskItem: Identifiable, Codable {
    var id: UUID
    var title: String
    var desc: String
    var deadline: Date?
    var quadrant: Quadrant
    var dateAdded: Date
    var completedDate: Date?
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, desc: String = "", deadline: Date? = nil, quadrant: Quadrant = .doFirst, dateAdded: Date = Date(), completedDate: Date? = nil, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.desc = desc
        self.deadline = deadline
        self.quadrant = quadrant
        self.dateAdded = dateAdded
        self.completedDate = completedDate
        self.isCompleted = isCompleted
    }
}

class TaskStore: ObservableObject {
    @Published var tasks: [TaskItem] = [] {
        didSet { save() }
    }

    private let key = "priority_matrix_tasks"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) else { return }
        tasks = decoded
    }

    func save() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    var activeTasks: [TaskItem] { tasks.filter { !$0.isCompleted } }
    var completedTasks: [TaskItem] { tasks.filter { $0.isCompleted } }

    func tasksFor(_ q: Quadrant) -> [TaskItem] {
        activeTasks.filter { $0.quadrant == q }
    }

    func addTask(_ t: TaskItem) { tasks.append(t) }

    func completeTask(_ id: UUID) {
        if let i = tasks.firstIndex(where: { $0.id == id }) {
            tasks[i].isCompleted = true
            tasks[i].completedDate = Date()
        }
    }

    func deleteTask(_ id: UUID) {
        tasks.removeAll { $0.id == id }
    }

    func moveTask(_ id: UUID, to q: Quadrant) {
        if let i = tasks.firstIndex(where: { $0.id == id }) {
            tasks[i].quadrant = q
        }
    }

    func updateTask(_ id: UUID, title: String, desc: String, deadline: Date?, quadrant: Quadrant) {
        if let i = tasks.firstIndex(where: { $0.id == id }) {
            tasks[i].title = title
            tasks[i].desc = desc
            tasks[i].deadline = deadline
            tasks[i].quadrant = quadrant
        }
    }

    func clearAll() {
        tasks.removeAll()
    }

    func completedThisWeek() -> [TaskItem] {
        let cal = Calendar.current
        let startOfWeek = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
        return completedTasks.filter { ($0.completedDate ?? Date.distantPast) >= startOfWeek }
    }

    func completedThisMonth() -> [TaskItem] {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: Date())
        let startOfMonth = cal.date(from: comps) ?? Date()
        return completedTasks.filter { ($0.completedDate ?? Date.distantPast) >= startOfMonth }
    }

    func completedPerDay(last days: Int) -> [(Date, Int)] {
        let cal = Calendar.current
        var result: [(Date, Int)] = []
        for i in 0..<days {
            let day = cal.date(byAdding: .day, value: -i, to: Date())!
            let start = cal.startOfDay(for: day)
            let end = cal.date(byAdding: .day, value: 1, to: start)!
            let count = completedTasks.filter {
                let d = $0.completedDate ?? Date.distantPast
                return d >= start && d < end
            }.count
            result.append((start, count))
        }
        return result.reversed()
    }

    func exportSummary() -> String {
        var s = "QuadFlow Export\n"
        s += "=====================\n\n"
        s += "Active Tasks: \(activeTasks.count)\n"
        s += "Completed Tasks: \(completedTasks.count)\n\n"
        for q in Quadrant.allCases {
            let active = tasksFor(q)
            let completed = completedTasks.filter { $0.quadrant == q }
            s += "\(q.rawValue): \(active.count) active, \(completed.count) completed\n"
            for t in active {
                s += "  - \(t.title)\n"
            }
        }
        return s
    }
}
