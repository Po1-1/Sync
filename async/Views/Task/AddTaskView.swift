//
//  AddTaskView.swift
//  async
//
//  Updated — Indigo/Purple DS palette
//

import SwiftUI

struct AddTaskView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var title             = ""
    @State private var selectedAssignees: Set<String> = []
    @State private var deadline          = Date()
    @State private var reminder: ReminderFrequency = .off

    private let indigo = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple = Color(red: 0.58, green: 0.28, blue: 0.90)

    var body: some View {
        NavigationStack {
            Form {
                Section(header: formHeader("Detail Tugas")) {
                    TextField("Judul Tugas", text: $title)
                    DatePicker("Deadline", selection: $deadline)
                }

                Section(
                    header: formHeader("Assign Anggota"),
                    footer: Text("Tugas terpisah akan dibuat untuk setiap anggota yang dipilih.")
                        .font(.caption).foregroundColor(.secondary)
                ) {
                    let eligible = viewModel.getEligibleAssignees()
                    if eligible.isEmpty {
                        Label(
                            viewModel.currentUserRole == .owner
                                ? "Belum ada Coordinator untuk di-assign."
                                : "Belum ada Member di divisi Anda.",
                            systemImage: "exclamationmark.circle"
                        )
                        .font(.caption).foregroundColor(.red)
                    } else {
                        Toggle("Pilih Semua", isOn: Binding(
                            get: { selectedAssignees.count == eligible.count && !eligible.isEmpty },
                            set: { isOn in
                                selectedAssignees = isOn ? Set(eligible.map { $0.name }) : []
                            }
                        ))
                        .tint(indigo)

                        ForEach(eligible) { user in
                            let division = getDivision(for: user.id)
                            Toggle("\(user.name) (\(division))", isOn: Binding(
                                get: { selectedAssignees.contains(user.name) },
                                set: { if $0 { selectedAssignees.insert(user.name) } else { selectedAssignees.remove(user.name) } }
                            ))
                            .tint(indigo)
                        }
                    }
                }

                if viewModel.activeEvent?.isProfessional == true {
                    Section(header: formHeader("Auto Reminder (Professional)")) {
                        Picker("Set Auto Reminder", selection: $reminder) {
                            ForEach(ReminderFrequency.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                    }
                }
            }
            .navigationTitle("Tambah Tugas")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Batal") { dismiss() }.foregroundColor(.secondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Simpan") {
                        for assignee in selectedAssignees {
                            viewModel.tasks.append(TaskItem(
                                eventId: viewModel.activeEvent!.id,
                                title: title,
                                deadline: deadline,
                                assignedTo: assignee,
                                status: .toDo,
                                reminder: reminder
                            ))
                        }
                        dismiss()
                    }
                    .disabled(title.isEmpty || selectedAssignees.isEmpty)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        (title.isEmpty || selectedAssignees.isEmpty)
                            ? AnyShapeStyle(Color.secondary)
                            : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                    )
                }
            }
        }
    }

    private func getDivision(for userId: UUID) -> String {
        guard let eventId = viewModel.activeEvent?.id else { return "-" }
        return viewModel.members.first(where: { $0.eventId == eventId && $0.userId == userId })?.division ?? "-"
    }

    private func formHeader(_ text: String) -> some View {
        Text(text).font(.system(size: 11, weight: .semibold))
            .foregroundColor(.secondary).textCase(.uppercase).tracking(0.5)
    }
}

