//
//  TaskListView.swift
//  async
//

import SwiftUI

private enum TaskDS {
    static let indigo      = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoMuted = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.10)
    static let purple      = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let warning     = Color(red: 0.97, green: 0.56, blue: 0.18)
    static let danger      = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let success     = Color(red: 0.13, green: 0.73, blue: 0.53)

    static let brandGradient = LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)
}

struct TaskListView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showingAddTask  = false
    @State private var taskToEdit:   TaskItem?
    @State private var taskToSubmit: TaskItem?

    var body: some View {
        NavigationStack {
            List {
                let currentUserName = viewModel.currentUser?.name ?? ""

                // MARK: My Tasks
                if viewModel.currentUserRole == .coordinator || viewModel.currentUserRole == .member {
                    Section {
                        let myTasks = viewModel.tasks.filter {
                            $0.eventId == viewModel.activeEvent?.id && $0.assignedTo == currentUserName
                        }
                        if myTasks.isEmpty {
                            emptyRow("Belum ada tugas untuk Anda.", icon: "checkmark.circle")
                        } else {
                            ForEach(myTasks) { task in
                                TaskRowView(task: task)
                                    .contentShape(Rectangle())
                                    .onTapGesture { taskToSubmit = task }
                            }
                        }
                    } header: { sectionHeader("Tugas Saya", icon: "person.fill.checkmark") }
                }

                // MARK: Delegated Tasks
                if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                    let delegated = viewModel.tasks.filter { task in
                        guard task.eventId == viewModel.activeEvent?.id && task.assignedTo != currentUserName else { return false }
                        if viewModel.currentUserRole == .owner { return true }
                        if let m = viewModel.members.first(where: {
                            $0.eventId == viewModel.activeEvent?.id &&
                            viewModel.getUser(byId: $0.userId)?.name == task.assignedTo
                        }) { return m.division == viewModel.currentUserDivision }
                        return false
                    }

                    if delegated.isEmpty {
                        Section {
                            emptyRow("Belum ada tugas yang Anda delegasikan.", icon: "tray")
                        } header: { sectionHeader("Tugas Delegasi", icon: "person.3.fill") }
                    } else {
                        let grouped  = Dictionary(grouping: delegated) { task -> String in
                            if let m = viewModel.members.first(where: {
                                $0.eventId == viewModel.activeEvent?.id &&
                                viewModel.getUser(byId: $0.userId)?.name == task.assignedTo
                            }) { return m.division }
                            return "Lainnya"
                        }
                        ForEach(grouped.keys.sorted(), id: \.self) { division in
                            Section {
                                ForEach(grouped[division] ?? []) { task in
                                    TaskRowView(task: task)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            // FIX: Semua tugas masuk ke halaman detail tanpa dicegat pop-up
                                            taskToEdit = task
                                        }
                                }
                            } header: {
                                HStack(spacing: 6) {
                                    Image(systemName: "folder.fill")
                                        .font(.system(size: 11))
                                        .foregroundStyle(TaskDS.brandGradient)
                                    Text("Divisi \(division)")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(TaskDS.indigo.opacity(0.65))
                                        .textCase(.uppercase)
                                        .tracking(0.5)
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Tugas")
            .toolbar {
                if (viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator)
                    && !(viewModel.activeEvent?.isEnded ?? false) {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingAddTask = true }) {
                            ZStack {
                                Circle().fill(TaskDS.indigoMuted).frame(width: 30, height: 30)
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(TaskDS.brandGradient)
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddTask)  { AddTaskView() }
            .sheet(item: $taskToEdit)   { task in EditTaskView(task: task) }
            .sheet(item: $taskToSubmit) { task in SubmitTaskView(task: task) }
        }
    }

    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(TaskDS.brandGradient)
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(TaskDS.indigo.opacity(0.65))
                .textCase(.uppercase)
                .tracking(0.5)
        }
    }

    private func emptyRow(_ text: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundColor(TaskDS.indigo.opacity(0.35))
            Text(text).font(.system(size: 14)).foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
        .listRowBackground(Color.clear)
    }
}

struct TaskRowView: View {
    var task: TaskItem

    var isLate: Bool { Date() > task.deadline && task.status != .done }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(isLate ? TaskDS.danger.opacity(0.12) : statusColor.opacity(0.12))
                        .frame(width: 38, height: 38)
                    Image(systemName: statusIcon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(isLate ? TaskDS.danger : statusColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(task.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(isLate ? TaskDS.danger : .primary)

                    HStack(spacing: 10) {
                        HStack(spacing: 4) {
                            Image(systemName: "person.fill").font(.system(size: 10))
                            Text(task.assignedTo)
                        }
                        HStack(spacing: 4) {
                            Image(systemName: "calendar").font(.system(size: 10))
                            Text(task.deadline, style: .date)
                        }
                    }
                    .font(.system(size: 12))
                    .foregroundColor(isLate ? TaskDS.danger.opacity(0.75) : .secondary)
                }

                Spacer()

                Text(task.status.rawValue)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(isLate ? TaskDS.danger : statusColor)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background((isLate ? TaskDS.danger : statusColor).opacity(0.12))
                    .clipShape(Capsule())
            }

            if !task.revisionHistory.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.arrow.triangle.2.circlepath")
                            .font(.system(size: 11))
                            .foregroundColor(TaskDS.warning)
                        Text("Catatan Revisi:")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(TaskDS.warning)
                    }
                    
                    ForEach(task.revisionHistory) { history in
                        HStack(alignment: .top, spacing: 6) {
                            Circle().fill(TaskDS.warning).frame(width: 4, height: 4).padding(.top, 4)
                            Text(history.notes)
                                .font(.system(size: 12))
                                .foregroundColor(TaskDS.warning)
                                .italic()
                        }
                    }
                }
                .padding(.leading, 50)
                .padding(.top, 2)
            }
            else if let notes = task.improvementNotes {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(TaskDS.warning)
                    Text(notes)
                        .font(.system(size: 12))
                        .foregroundColor(TaskDS.warning)
                        .italic()
                }
                .padding(.leading, 50)
            }
        }
        .padding(.vertical, 6)
    }

    var statusColor: Color {
        switch task.status {
        case .toDo:  return TaskDS.indigo.opacity(0.60)
        case .done:  return TaskDS.success
        }
    }

    var statusIcon: String {
        switch task.status {
        case .toDo:  return "circle"
        case .done:  return "checkmark.circle.fill"
        }
    }
}
