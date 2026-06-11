import SwiftUI

struct EditScheduleView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    var schedule: Schedule

    @State private var title           = ""
    @State private var startDate       = Date()
    @State private var endDate         = Date()
    @State private var selectedTargets: Set<String> = []

    private let indigo  = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple  = Color(red: 0.58, green: 0.28, blue: 0.90)
    private let danger  = Color(red: 0.94, green: 0.27, blue: 0.27)

    var body: some View {
        Form {
            Section(header: formHeader("Detail Jadwal")) {
                TextField("Nama Kegiatan/Rapat", text: $title)
                DatePicker("Waktu Mulai",  selection: $startDate, displayedComponents: [.date, .hourAndMinute])
                DatePicker("Waktu Selesai", selection: $endDate,  in: startDate..., displayedComponents: [.date, .hourAndMinute])
            }

            Section(header: formHeader("Peserta Rapat")) {
                if viewModel.currentUserRole == .owner {
                    Toggle("Semua Anggota (General)", isOn: Binding(
                        get: { selectedTargets.contains("General") },
                        set: { if $0 { selectedTargets = ["General"] } else { selectedTargets.remove("General") } }
                    ))
                    .tint(indigo)

                    if !selectedTargets.contains("General") {
                        Toggle("Owner & Coordinator Saja", isOn: Binding(
                            get: { selectedTargets.contains("Core") },
                            set: { if $0 { selectedTargets.insert("Core") } else { selectedTargets.remove("Core") } }
                        ))
                        .tint(indigo)

                        let divisions = viewModel.getActiveEventDivisions()
                        if divisions.isEmpty {
                            Label("Belum ada divisi yang dibuat.", systemImage: "exclamationmark.circle")
                                .font(.caption).foregroundColor(.red)
                        } else {
                            ForEach(divisions, id: \.id) { div in
                                Toggle("Divisi \(div.name)", isOn: Binding(
                                    get: { selectedTargets.contains(div.name) },
                                    set: { if $0 { selectedTargets.insert(div.name) } else { selectedTargets.remove(div.name) } }
                                ))
                                .tint(indigo)
                            }
                        }
                    }
                } else if viewModel.currentUserRole == .coordinator {
                    HStack(spacing: 8) {
                        Image(systemName: "person.2.fill")
                            .foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                            .font(.system(size: 14))
                        Text("Rapat Divisi: \(viewModel.currentUserDivision)")
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section {
                Button(role: .destructive, action: {
                    viewModel.schedules.removeAll { $0.id == schedule.id }
                    dismiss()
                }) {
                    HStack {
                        Spacer()
                        Label("Hapus Jadwal", systemImage: "trash")
                            .font(.system(size: 15, weight: .semibold))
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("Edit Jadwal")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            title          = schedule.title
            startDate      = schedule.date
            endDate        = schedule.endDate
            selectedTargets = Set(schedule.assignedTo)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Simpan") {
                    if let i = viewModel.schedules.firstIndex(where: { $0.id == schedule.id }) {
                        viewModel.schedules[i].title      = title
                        viewModel.schedules[i].date       = startDate
                        viewModel.schedules[i].endDate    = endDate
                        viewModel.schedules[i].assignedTo = Array(selectedTargets)
                    }
                    dismiss()
                }
                .disabled(title.isEmpty || selectedTargets.isEmpty)
                .fontWeight(.semibold)
                .foregroundStyle(
                    (title.isEmpty || selectedTargets.isEmpty)
                        ? AnyShapeStyle(Color.secondary)
                        : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                )
            }
        }
        .environment(\.locale, Locale(identifier: "id_ID"))
    }

    private func formHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.secondary)
            .textCase(.uppercase)
            .tracking(0.5)
    }
}
