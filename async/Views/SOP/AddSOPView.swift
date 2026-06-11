//  async
//
//  Updated — Indigo/Purple DS palette (matches DashboardView)
//

import SwiftUI

// Struct lokal untuk menangani input dinamis di UI
struct SOPSectionInput: Identifiable {
    let id = UUID()
    var title: String = ""
    var content: String = ""
}

struct AddSOPView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var title       = ""
    @State private var description = ""
    @State private var videoURL    = ""
    @State private var fileURL     = ""
    
    // State baru untuk menangani multiple sections
    @State private var sections: [SOPSectionInput] = [SOPSectionInput()]

    private let indigo = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple = Color(red: 0.58, green: 0.28, blue: 0.90)

    var body: some View {
        NavigationStack {
            Form {
                // 1. HEADER UTAMA
                Section(header: sectionHeader("Informasi Utama")) {
                    TextField("Judul SOP (Wajib)", text: $title)
                        .font(.headline)
                    
                    // Menggunakan TextEditor agar bisa Enter berkali-kali
                    ZStack(alignment: .topLeading) {
                        if description.isEmpty {
                            Text("Deskripsi Singkat / Tujuan SOP")
                                .foregroundColor(Color(UIColor.placeholderText))
                                .padding(.top, 8)
                        }
                        
                        TextEditor(text: $description)
                            .frame(minHeight: 80)
                            .padding(.horizontal, -4) // Menyamakan rata pinggir dengan TextField
                            .scrollContentBackground(.hidden) // Menghilangkan background bawaan agar menyatu dengan Form
                    }
                }
                
                // 2. DYNAMIC SECTIONS
                ForEach($sections) { $section in
                    Section(header:
                        HStack {
                            sectionHeader("Bagian SOP")
                            Spacer()
                            
                            Button(action: {
                                withAnimation {
                                    sections.removeAll(where: { $0.id == $section.wrappedValue.id })
                                }
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                                    .font(.system(size: 16))
                            }
                            .buttonStyle(.plain)
                        }
                    ) {
                        TextField("Judul Bagian (Contoh: Tahap Persiapan)", text: $section.title)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        // TextEditor untuk deskripsi lengkap tiap section
                        ZStack(alignment: .topLeading) {
                            if section.content.isEmpty {
                                Text("Isi deskripsi lengkap...")
                                    .foregroundColor(Color(UIColor.placeholderText))
                                    .padding(.top, 8)
                            }
                            
                            TextEditor(text: $section.content)
                                .frame(minHeight: 120) // Tinggi awal agar lebih lega
                                .padding(.horizontal, -4)
                                .scrollContentBackground(.hidden)
                        }
                    }
                }
                
                // 3. TOMBOL TAMBAH SECTION
                Section {
                    Button(action: {
                        withAnimation {
                            sections.append(SOPSectionInput())
                        }
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Tambah Bagian Baru")
                                .fontWeight(.bold)
                        }
                        .foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        .frame(maxWidth: .infinity, alignment: .center)
                    }
                }

                // 4. UNGGAHAN TAMBAHAN
                Section(header: sectionHeader("Unggahan Tambahan (Opsional)")) {
                    HStack {
                        Image(systemName: "link")
                            .foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        TextField("Link Video Tutorial", text: $videoURL)
                    }
                    HStack {
                        Image(systemName: "folder.fill")
                            .foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        TextField("Link File Dokumentasi", text: $fileURL)
                    }
                }
            }
            .navigationTitle("Tambah SOP")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Batal") { dismiss() }
                        .foregroundColor(.secondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Simpan") { saveSOP() }
                        .disabled(title.isEmpty)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            title.isEmpty
                                ? AnyShapeStyle(Color.secondary)
                                : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        )
                }
            }
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.secondary)
            .textCase(.uppercase)
            .tracking(0.5)
    }

    func saveSOP() {
        guard let activeID = viewModel.activeEvent?.id else { return }
        
        var combinedDescription = description
        
        for section in sections {
            if !section.title.isEmpty || !section.content.isEmpty {
                combinedDescription += "\n\n### \(section.title)\n\(section.content)"
            }
        }
        
        let newSOP = SOPItem(
            eventId: activeID,
            title: title,
            description: combinedDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            videoURL: videoURL.isEmpty ? nil : videoURL,
            fileURL: fileURL.isEmpty ? nil : fileURL
        )
        viewModel.sops.append(newSOP)
        dismiss()
    }
}
