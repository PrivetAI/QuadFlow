import SwiftUI

struct AddTaskView: View {
    @EnvironmentObject var store: TaskStore
    @State private var title = ""
    @State private var desc = ""
    @State private var hasDeadline = false
    @State private var deadline = Date()
    @State private var selectedQuadrant: Quadrant = .doFirst
    @State private var showSuccess = false

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    Text("Add Task")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 12)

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

                        if hasDeadline {
                            DatePicker("", selection: $deadline, displayedComponents: .date)
                                .datePickerStyle(WheelDatePickerStyle())
                                .labelsHidden()
                                .colorScheme(.dark)
                        }
                    }
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("QUADRANT")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(Theme.cyan)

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
                    }
                    .padding(.horizontal, 20)

                    Button(action: saveTask) {
                        Text(showSuccess ? "Saved!" : "Save Task")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(showSuccess ? Theme.lime.opacity(0.8) : (title.isEmpty ? Theme.dimGray : Theme.electricBlue))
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
        showSuccess = true
        title = ""
        desc = ""
        hasDeadline = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showSuccess = false
        }
    }
}
