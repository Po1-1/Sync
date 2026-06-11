//
//  AddScheduleView.swift
//  async
//

import SwiftUI

struct AddScheduleView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    var initialDate: Date = Date()

    @State private var title           = ""
    @State private var startDate       = Date()
    @State private var endDate         = Date().addingTimeInterval(3600)
    @State private var selectedTargets: Set<String> = []
    @State private var reminder: ReminderFrequency  = .off
    @State private var isPresenceRequired = false // POIN 9: Toggle Wajib Absen

    private let indigo = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple = Color(red: 0.58, green: 0.28, blue: 0.90)

    var body: some View {
        NavigationStack {
            Form {
                Section(header: formHeader("Detail Jadwal")) {
                    TextField("Nama Kegiatan/Rapat", text: $title)
                    DatePicker("Waktu Mulai", selection: $startDate)
                    DatePicker("Waktu Selesai", selection: $endDate, in: startDate...)
                    
                    // POIN 9: Toggle Wajib Absensi
                    if viewModel.activeEvent?.isProfessional == true {
                                            Toggle("Wajib Absensi?", isOn: $isPresenceRequired)
                                                .tint(indigo)
                                        }
                }

                Section(header: formHeader("Ditugaskan Ke")) {
                    if viewModel.currentUserRole == .owner {
                        Toggle("Semua Anggota (General)", isOn: Binding(
                            get: { selectedTargets.contains("General") },
                            set: { if $0 { selectedTargets = ["General"] } else { selectedTargets.remove("General") } }
                        )).tint(indigo)

                        if !selectedTargets.contains("General") {
                            Toggle("Owner & Coordinator Saja", isOn: Binding(
                                get: { selectedTargets.contains("Core") },
                                set: { if $0 { selectedTargets.insert("Core") } else { selectedTargets.remove("Core") } }
                            )).tint(indigo)

                            let divisions = viewModel.getActiveEventDivisions()
                            if divisions.isEmpty {
                                Label("Belum ada divisi yang dibuat.", systemImage: "exclamationmark.circle").font(.caption).foregroundColor(.red)
                            } else {
                                ForEach(divisions, id: \.id) { div in
                                    Toggle("Divisi \(div.name)", isOn: Binding(
                                        get: { selectedTargets.contains(div.name) },
                                        set: { if $0 { selectedTargets.insert(div.name) } else { selectedTargets.remove(div.name) } }
                                    )).tint(indigo)
                                }
                            }
                        }
                    } else if viewModel.currentUserRole == .coordinator {
                        HStack(spacing: 8) {
                            Image(systemName: "person.2.fill")
                                .foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)).font(.system(size: 14))
                            Text("Rapat Divisi: \(viewModel.currentUserDivision)").foregroundColor(.secondary)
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
            .onAppear {
                startDate = initialDate
                endDate   = initialDate.addingTimeInterval(3600)
                if viewModel.currentUserRole == .owner { selectedTargets = ["General"] }
                else if viewModel.currentUserRole == .coordinator { selectedTargets = [viewModel.currentUserDivision] }
            }
            .navigationTitle("Tambah Jadwal")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Batal") { dismiss() }.foregroundColor(.secondary) }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Simpan") {
                        // PERBAIKAN: id: UUID() sudah dihapus dari sini
                        let newSchedule = Schedule(
                            eventId: viewModel.activeEvent!.id,
                            title: title,
                            date: startDate,
                            endDate: endDate,
                            location: "Online",
                            creatorId: viewModel.currentUser!.id,
                            assignedTo: Array(selectedTargets),
                            reminder: reminder,
                            isPresenceRequired: isPresenceRequired // Simpan data absensi
                        )
                        viewModel.schedules.append(newSchedule)
                        dismiss()
                    }
                    .disabled(title.isEmpty || selectedTargets.isEmpty)
                    .fontWeight(.semibold)
                    .foregroundStyle((title.isEmpty || selectedTargets.isEmpty) ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)))
                }
            }
        }
    }

    private func formHeader(_ text: String) -> some View {
        Text(text).font(.system(size: 11, weight: .semibold)).foregroundColor(.secondary).textCase(.uppercase).tracking(0.5)
    }
}
