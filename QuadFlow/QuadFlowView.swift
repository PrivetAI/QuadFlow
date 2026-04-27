import SwiftUI

struct QuadFlowView: View {
    @EnvironmentObject var store: TaskStore
    @State private var editingTask: TaskItem?
    @State private var showEditSheet = false
    @State private var showAddSheet = false
    @State private var moveTask: TaskItem?
    @State private var showMoveSheet = false

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            VStack(spacing: 0) {
                Text("QuadFlow")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 8)
                    .padding(.bottom, 8)

                GeometryReader { geo in
                    let spacing: CGFloat = 6
                    let w = (geo.size.width - spacing) / 2
                    let h = (geo.size.height - spacing) / 2
                    VStack(spacing: spacing) {
                        HStack(spacing: spacing) {
                            quadrantCell(quadrant: .doFirst, width: w, height: h)
                            quadrantCell(quadrant: .schedule, width: w, height: h)
                        }
                        HStack(spacing: spacing) {
                            quadrantCell(quadrant: .delegate, width: w, height: h)
                            quadrantCell(quadrant: .eliminate, width: w, height: h)
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: { showAddSheet = true }) {
                        ZStack {
                            Circle()
                                .fill(Theme.electricBlue)
                                .frame(width: 52, height: 52)
                                .shadow(color: Theme.electricBlue.opacity(0.6), radius: 8)
                            PlusCircleIcon()
                                .stroke(Color.white, lineWidth: 2)
                                .frame(width: 24, height: 24)
                        }
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddTaskSheet(store: store)
        }
        .sheet(isPresented: $showEditSheet) {
            if let task = editingTask {
                EditTaskSheet(store: store, task: task)
            }
        }
        .sheet(isPresented: $showMoveSheet) {
            if let task = moveTask {
                MoveTaskSheet(store: store, task: task)
            }
        }
    }

    func quadrantCell(quadrant: Quadrant, width: CGFloat, height: CGFloat) -> some View {
        let color = Theme.colorFor(quadrant)
        let tasks = store.tasksFor(quadrant)
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(color.opacity(0.5), lineWidth: 1.5)
                )
                .shadow(color: color.opacity(0.3), radius: 6)

            VStack(alignment: .leading, spacing: 4) {
                Text(quadrant.rawValue.uppercased())
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(color)
                    .padding(.top, 8)
                    .padding(.leading, 8)

                Text(tasks.count == 1 ? "1 task" : "\(tasks.count) tasks")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(color.opacity(0.6))
                    .padding(.leading, 8)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 4) {
                        ForEach(tasks) { task in
                            taskCard(task: task, color: color)
                        }
                    }
                    .padding(.horizontal, 6)
                    .padding(.bottom, 6)
                }
            }
        }
        .frame(width: width, height: height)
    }

    func taskCard(task: TaskItem, color: Color) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                if let deadline = task.deadline {
                    Text(formatDate(deadline))
                        .font(.system(size: 9))
                        .foregroundColor(color.opacity(0.7))
                }
            }
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(color.opacity(0.25), lineWidth: 0.5)
                )
        )
        .onTapGesture {
            editingTask = task
            showEditSheet = true
        }
        .onLongPressGesture {
            moveTask = task
            showMoveSheet = true
        }
    }

    func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        return f.string(from: date)
    }
}

struct AddTaskSheet: View {
    @ObservedObject var store: TaskStore
    @Environment(\.presentationMode) var presentationMode
    @State private var title = ""
    @State private var desc = ""
    @State private var hasDeadline = false
    @State private var deadline = Date()
    @State private var selectedQuadrant: Quadrant = .doFirst

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    Text("Add Task")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("TITLE")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)
                        TextField("Task title", text: $title)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardBg))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.electricBlue.opacity(0.3), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("DESCRIPTION")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)
                        TextField("Optional description", text: $desc)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardBg))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.electricBlue.opacity(0.3), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(isOn: $hasDeadline) {
                            Text("DEADLINE")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundColor(Theme.cyan)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Theme.electricBlue))
                        .padding(.horizontal, 20)

                        if hasDeadline {
                            DatePicker("", selection: $deadline, displayedComponents: .date)
                                .datePickerStyle(WheelDatePickerStyle())
                                .labelsHidden()
                                .colorScheme(.dark)
                                .padding(.horizontal, 20)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("QUADRANT")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)
                            .padding(.leading, 20)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(Quadrant.allCases, id: \.self) { q in
                                Button(action: { selectedQuadrant = q }) {
                                    Text(q.rawValue)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(selectedQuadrant == q ? .white : Theme.colorFor(q))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(selectedQuadrant == q ? Theme.colorFor(q).opacity(0.6) : Theme.cardBg)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Theme.colorFor(q).opacity(0.5), lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    Button(action: saveTask) {
                        Text("Save Task")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(title.isEmpty ? Theme.dimGray : Theme.electricBlue)
                            )
                            .shadow(color: title.isEmpty ? .clear : Theme.electricBlue.opacity(0.4), radius: 8)
                    }
                    .disabled(title.isEmpty)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
    }

    func saveTask() {
        let task = TaskItem(title: title, desc: desc, deadline: hasDeadline ? deadline : nil, quadrant: selectedQuadrant)
        store.addTask(task)
        presentationMode.wrappedValue.dismiss()
    }
}

struct EditTaskSheet: View {
    @ObservedObject var store: TaskStore
    var task: TaskItem
    @Environment(\.presentationMode) var presentationMode
    @State private var title: String = ""
    @State private var desc: String = ""
    @State private var hasDeadline = false
    @State private var deadline = Date()
    @State private var selectedQuadrant: Quadrant = .doFirst

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    Text("Edit Task")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("TITLE")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)
                        TextField("Task title", text: $title)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardBg))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.electricBlue.opacity(0.3), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("DESCRIPTION")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)
                        TextField("Optional description", text: $desc)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardBg))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.electricBlue.opacity(0.3), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)

                    Toggle(isOn: $hasDeadline) {
                        Text("DEADLINE")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: Theme.electricBlue))
                    .padding(.horizontal, 20)

                    if hasDeadline {
                        DatePicker("", selection: $deadline, displayedComponents: .date)
                            .datePickerStyle(WheelDatePickerStyle())
                            .labelsHidden()
                            .colorScheme(.dark)
                            .padding(.horizontal, 20)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("QUADRANT")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)
                            .padding(.leading, 20)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(Quadrant.allCases, id: \.self) { q in
                                Button(action: { selectedQuadrant = q }) {
                                    Text(q.rawValue)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(selectedQuadrant == q ? .white : Theme.colorFor(q))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(selectedQuadrant == q ? Theme.colorFor(q).opacity(0.6) : Theme.cardBg)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Theme.colorFor(q).opacity(0.5), lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    HStack(spacing: 12) {
                        Button(action: {
                            store.updateTask(task.id, title: title, desc: desc, deadline: hasDeadline ? deadline : nil, quadrant: selectedQuadrant)
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text("Update")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.electricBlue))
                        }

                        Button(action: {
                            store.deleteTask(task.id)
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text("Delete")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Theme.magenta))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .onAppear {
            title = task.title
            desc = task.desc
            hasDeadline = task.deadline != nil
            deadline = task.deadline ?? Date()
            selectedQuadrant = task.quadrant
        }
    }
}

struct MoveTaskSheet: View {
    @ObservedObject var store: TaskStore
    var task: TaskItem
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Move Task")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 20)

                Text(task.title)
                    .font(.system(size: 16))
                    .foregroundColor(Theme.cyan)

                ForEach(Quadrant.allCases, id: \.self) { q in
                    Button(action: {
                        store.moveTask(task.id, to: q)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Circle()
                                .fill(Theme.colorFor(q))
                                .frame(width: 12, height: 12)
                            Text(q.rawValue)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            Spacer()
                            if q == task.quadrant {
                                Text("Current")
                                    .font(.system(size: 12))
                                    .foregroundColor(Theme.cyan)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(q == task.quadrant ? Theme.colorFor(q).opacity(0.2) : Theme.cardBg)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Theme.colorFor(q).opacity(0.3), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 20)
                }
                Spacer()
            }
        }
    }
}
