//
//  EditTaskView.swift
//  async
//

import SwiftUI

struct EditTaskView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    var task: TaskItem

    @State private var title            = ""
    @State private var assigneeName     = ""
    @State private var deadline         = Date()
    @State private var reminder: ReminderFrequency = .off
    @State private var status: TaskStatus = .toDo
    @State private var improvementNotes = ""
    @State private var showingDeleteAlert = false
    
    // MARK: State untuk Flow Revisi & Blur PRO
    @State private var showRevisionPopup = false
    @State private var revisionText      = ""
    @State private var showingProAlert   = false
    @State private var showHistorySheet  = false
    @State private var showingEditEvent  = false

    var isEnded: Bool { viewModel.activeEvent?.isEnded ?? false }
    var isPro: Bool   { viewModel.activeEvent?.isProfessional ?? false }

    private let indigo = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple = Color(red: 0.58, green: 0.28, blue: 0.90)

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Riwayat Revisi (Dengan Blur Jika Free Plan)
                Section(header: formHeader("Riwayat Revisi")) {
                    ZStack {
                        VStack(alignment: .leading, spacing: 6) {
                            if task.revisionHistory.isEmpty {
                                Text("Belum ada riwayat revisi.")
                                    .font(.caption).foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 4)
                            } else {
                                ForEach(task.revisionHistory.sorted(by: { $0.date > $1.date })) { history in
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Image(systemName: "clock.fill").foregroundColor(.orange)
                                            Text(history.date, style: .date)
                                            Text(history.date, style: .time)
                                            Spacer()
                                            Text("\(history.previousStatusStr) ➔ \(history.newStatusStr)")
                                                .font(.caption).bold().foregroundColor(.secondary)
                                        }
                                        .font(.system(size: 12))
                                        
                                        Text("Catatan: \(history.notes)")
                                            .font(.system(size: 14)).italic()
                                            .foregroundColor(.primary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        .blur(radius: isPro ? 0 : 5)
                        .allowsHitTesting(isPro) // Menonaktifkan scroll/klik jika blur
                        
                        if !isPro {
                            VStack(spacing: 8) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(purple)
                                Button("Try PRO Plan") {
                                    showingProAlert = true
                                }
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                                .clipShape(Capsule())
                                .shadow(color: purple.opacity(0.3), radius: 4, y: 2)
                            }
                        }
                    }
                    
                    // Tombol Lihat Riwayat Revisi (Luar dari Blur)
                    if !task.revisionHistory.isEmpty {
                        Button(action: {
                            if isPro {
                                showHistorySheet = true
                            } else {
                                showingProAlert = true
                            }
                        }) {
                            HStack {
                                Image(systemName: "clock.arrow.circlepath")
                                Text("Lihat Riwayat Revisi (\(task.revisionHistory.count))")
                                Spacer()
                                if !isPro {
                                    Image(systemName: "lock.fill").foregroundColor(purple)
                                } else {
                                    Image(systemName: "chevron.right").font(.caption).foregroundColor(.gray)
                                }
                            }
                            .foregroundColor(indigo)
                        }
                    }
                }

                Section(header: formHeader("Detail Tugas")) {
                    TextField("Judul Tugas", text: $title)
                    let eligible = viewModel.getEligibleAssignees()
                    if eligible.isEmpty {
                        Label(
                            viewModel.currentUserRole == .owner ? "Belum ada Coordinator." : "Belum ada Member.",
                            systemImage: "exclamationmark.circle"
                        )
                        .font(.caption).foregroundColor(.red)
                    } else {
                        Picker("Assign Anggota", selection: $assigneeName) {
                            ForEach(eligible) { Text($0.name).tag($0.name) }
                        }
                    }
                    DatePicker("Deadline", selection: $deadline)
                }
                .disabled(isEnded)

                if isPro {
                    Section(header: formHeader("Auto Reminder (Professional)")) {
                        Picker("Set Auto Reminder", selection: $reminder) {
                            ForEach(ReminderFrequency.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                    }
                    .disabled(isEnded)
                }

                Section(header: formHeader("Status & Review Bukti")) {
                    Picker("Status", selection: $status) {
                        ForEach(TaskStatus.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .disabled(isEnded)

                    if task.proofLinks.isEmpty {
                        Text("Anggota belum mengunggah bukti.")
                            .font(.caption).foregroundColor(.secondary)
                    } else {
                        ForEach(task.proofLinks, id: \.self) { link in
                            if link.hasPrefix("File: ") {
                                Label(link, systemImage: "doc.fill").foregroundColor(indigo).padding(.vertical, 2)
                            } else {
                                Link(destination: URL(string: link) ?? URL(string: "[https://google.com](https://google.com)")!) {
                                    Label(link, systemImage: "link").foregroundColor(indigo)
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }

                if !isEnded {
                    Section {
                        Button(role: .destructive, action: { showingDeleteAlert = true }) {
                            HStack {
                                Spacer()
                                Label("Hapus Tugas", systemImage: "trash")
                                    .font(.system(size: 15, weight: .semibold))
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle(isEnded ? "Detail Tugas" : "Review & Edit Tugas")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                title            = task.title
                assigneeName     = task.assignedTo
                deadline         = task.deadline
                reminder         = task.reminder
                status           = task.status
                improvementNotes = task.improvementNotes ?? ""
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(isEnded ? "Tutup" : "Batal") { dismiss() }.foregroundColor(.secondary)
                }
                if !isEnded {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Simpan") {
                            // Cek apakah status diturunkan (Undone) dari Done ke ToDo/Doing
                            if task.status == .done && status != .done {
                                showRevisionPopup = true
                            } else {
                                saveTaskAndDismiss(revisionNote: nil)
                            }
                        }
                        .disabled(title.isEmpty || assigneeName.isEmpty)
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            (title.isEmpty || assigneeName.isEmpty)
                                ? AnyShapeStyle(Color.secondary)
                                : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        )
                    }
                }
            }
            .alert("Hapus Tugas?", isPresented: $showingDeleteAlert) {
                Button("Batal", role: .cancel) { }
                Button("Hapus", role: .destructive) {
                    viewModel.tasks.removeAll { $0.id == task.id }
                    dismiss()
                }
            } message: {
                Text("Apakah Anda yakin ingin menghapus tugas ini? Aksi ini tidak dapat dibatalkan.")
            }
            .alert("Upgrade to use these features", isPresented: $showingProAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Try PRO Plan") {
                    showingEditEvent = true
                }
            } message: {
                Text("Fitur Task History khusus untuk pengguna PRO. Upgrade sekarang.")
            }
            // Panggil Halaman Edit Event Jika Try PRO Plan ditekan
            .sheet(isPresented: $showingEditEvent) {
                if let event = viewModel.activeEvent {
                    EditEventView(event: event)
                }
            }
            .sheet(isPresented: $showRevisionPopup) {
                VStack(spacing: 20) {
                    Text("Catatan Revisi Tugas").font(.headline)
                    Text("Anda mengubah tugas ini kembali menjadi '\(status.rawValue)'. Silakan berikan catatan revisi agar anggota tim Anda tahu apa yang harus diperbaiki.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                    
                    TextField("Masukkan alasan/catatan revisi...", text: $revisionText)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                    
                    Button("Kirim Revisi & Simpan") {
                        saveTaskAndDismiss(revisionNote: revisionText)
                        showRevisionPopup = false
                        revisionText = ""
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(indigo)
                    .disabled(revisionText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
                .presentationDetents([.fraction(0.35)])
            }
            // SHEET: Histori Revisi (Khusus PRO)
            .sheet(isPresented: $showHistorySheet) {
                NavigationStack {
                    List {
                        ForEach(task.revisionHistory.sorted(by: { $0.date > $1.date })) { history in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Image(systemName: "clock.fill").foregroundColor(.orange)
                                    Text(history.date, style: .date)
                                    Text(history.date, style: .time)
                                    Spacer()
                                    Text("\(history.previousStatusStr) ➔ \(history.newStatusStr)")
                                        .font(.caption).bold().foregroundColor(.secondary)
                                }
                                .font(.system(size: 12))
                                
                                Text("Catatan: \(history.notes)")
                                    .font(.system(size: 14)).italic()
                                    .foregroundColor(.primary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .navigationTitle("Riwayat Revisi")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Tutup") { showHistorySheet = false }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
        }
    }

    private func formHeader(_ text: String) -> some View {
        Text(text).font(.system(size: 11, weight: .semibold))
            .foregroundColor(.secondary).textCase(.uppercase).tracking(0.5)
    }
    
    // MARK: Fungsi Eksekusi Simpan
    private func saveTaskAndDismiss(revisionNote: String?) {
        if let i = viewModel.tasks.firstIndex(where: { $0.id == task.id }) {
            viewModel.tasks[i].title            = title
            viewModel.tasks[i].assignedTo       = assigneeName
            viewModel.tasks[i].deadline         = deadline
            viewModel.tasks[i].reminder         = reminder
            viewModel.tasks[i].status           = status
            viewModel.tasks[i].improvementNotes = improvementNotes.isEmpty ? nil : improvementNotes
            
            // Tambahkan ke History jika ada notes revisi
            if let note = revisionNote, !note.isEmpty {
                let newHistory = TaskRevision(
                    date: Date(),
                    notes: note,
                    previousStatusStr: task.status.rawValue,
                    newStatusStr: status.rawValue
                )
                viewModel.tasks[i].revisionHistory.append(newHistory)
            }
        }
        dismiss()
    }
}
