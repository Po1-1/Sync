//
//  MonthlyRecapView.swift
//  async
//

import SwiftUI

struct MonthlyRecapView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showingAddNote = false
    @State private var noteText = ""
    
    // MARK: - State Filter Tanggal
    @State private var startDate = Date().addingTimeInterval(-30 * 24 * 60 * 60)
    @State private var endDate = Date()
    
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: List utama yang memuat filter dan konten
                List {
                    Section(header: Text("Filter Periode")) {
                        DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                        DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                    }
                    
                    let eventNotes = viewModel.recapNotes.filter { note in
                        note.eventID == viewModel.activeEvent?.id &&
                        note.date >= startDate &&
                        note.date <= endDate.addingTimeInterval(24 * 60 * 60)
                    }.sorted(by: { $0.date > $1.date })
                    
                    if eventNotes.isEmpty {
                        Section {
                            HStack {
                                Spacer()
                                VStack(spacing: 12) {
                                    Image(systemName: "doc.text.magnifyingglass")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray.opacity(0.5))
                                    Text("Tidak ada catatan ditemukan.")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 20)
                        }
                    } else {
                        Section(header: Text("Riwayat Catatan")) {
                            ForEach(eventNotes) { note in
                                RecapCard(note: note)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                    .listRowBackground(Color.clear)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Rekap Bulanan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddNote = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(Color(red: 0.29, green: 0.34, blue: 0.90))
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddNote) {
            NavigationView {
                Form {
                    Section(header: Text("Catatan Baru")) {
                        TextEditor(text: $noteText)
                            .frame(height: 150)
                    }
                }
                .navigationTitle("Tambah Rekap")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Batal") { showingAddNote = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Simpan") {
                            saveNote()
                            showingAddNote = false
                        }
                        .disabled(noteText.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
    }
    
    private func saveNote() {
        guard let eventId = viewModel.activeEvent?.id,
              let userName = viewModel.currentUser?.name else { return }
        
        let targetDivision = viewModel.currentUserRole == .owner ? "Owner" : viewModel.currentUserDivision
        
        let newNote = RecapNote(
            id: UUID(),
            eventID: eventId,
            divisionName: targetDivision,
            authorName: userName,
            content: noteText,
            date: Date()
        )
        viewModel.recapNotes.append(newNote)
        noteText = ""
    }
}

struct RecapCard: View {
    let note: RecapNote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(note.divisionName)
                    .font(.caption).bold()
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Color(red: 0.58, green: 0.28, blue: 0.90).opacity(0.15))
                    .foregroundColor(Color(red: 0.58, green: 0.28, blue: 0.90))
                    .clipShape(Capsule())
                
                Spacer()
                
                Text(note.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(note.content)
                .font(.system(size: 15))
                .foregroundColor(.primary)
            
            Divider()
            
            HStack(spacing: 6) {
                Image(systemName: "pencil.tip.crop.circle")
                    .foregroundColor(.gray)
                Text("Ditulis oleh: \(note.authorName)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.05), radius: 5, y: 2)
    }
}
