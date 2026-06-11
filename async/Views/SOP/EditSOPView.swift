//
//  EditSOPView.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 11/05/26.
//

import SwiftUI

struct EditSOPView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    @Binding var sopToEdit: SOPItem
    
    @State private var title       = ""
    @State private var description = ""
    @State private var videoURL    = ""
    @State private var fileURL     = ""
    @State private var sections: [SOPSectionInput] = []

    private let indigo = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple = Color(red: 0.58, green: 0.28, blue: 0.90)

    var body: some View {
        NavigationStack {
            Form {
                Section(header: sectionHeader("Informasi Utama")) {
                    TextField("Judul SOP (Wajib)", text: $title)
                        .font(.headline)
                    
                    ZStack(alignment: .topLeading) {
                        if description.isEmpty {
                            Text("Deskripsi Singkat / Tujuan SOP")
                                .foregroundColor(Color(UIColor.placeholderText))
                                .padding(.top, 8)
                        }
                        TextEditor(text: $description)
                            .frame(minHeight: 80)
                            .padding(.horizontal, -4)
                            .scrollContentBackground(.hidden)
                    }
                }
                
                ForEach($sections) { $section in
                    Section(header:
                        HStack {
                            sectionHeader("Bagian SOP")
                            Spacer()
                            Button(action: {
                                withAnimation { sections.removeAll(where: { $0.id == $section.wrappedValue.id }) }
                            }) {
                                Image(systemName: "minus.circle.fill").foregroundColor(.red).font(.system(size: 16))
                            }.buttonStyle(.plain)
                        }
                    ) {
                        TextField("Judul Bagian", text: $section.title).font(.subheadline).fontWeight(.semibold)
                        ZStack(alignment: .topLeading) {
                            if section.content.isEmpty {
                                Text("Isi deskripsi lengkap...")
                                    .foregroundColor(Color(UIColor.placeholderText)).padding(.top, 8)
                            }
                            TextEditor(text: $section.content)
                                .frame(minHeight: 120)
                                .padding(.horizontal, -4)
                                .scrollContentBackground(.hidden)
                        }
                    }
                }
                
                Section {
                    Button(action: {
                        withAnimation { sections.append(SOPSectionInput()) }
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Tambah Bagian Baru").fontWeight(.bold)
                        }
                        .foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        .frame(maxWidth: .infinity, alignment: .center)
                    }
                }

                Section(header: sectionHeader("Unggahan Tambahan")) {
                    HStack {
                        Image(systemName: "link").foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        TextField("Link Video Tutorial", text: $videoURL)
                    }
                    HStack {
                        Image(systemName: "folder.fill").foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                        TextField("Link File Dokumentasi", text: $fileURL)
                    }
                }
            }
            .navigationTitle("Edit SOP")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Batal") { dismiss() }.foregroundColor(.secondary) }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Simpan") { saveChanges() }
                        .disabled(title.isEmpty)
                        .fontWeight(.bold)
                        .foregroundStyle(title.isEmpty ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)))
                }
            }
            .onAppear(perform: loadExistingData)
        }
    }
    
    private func sectionHeader(_ text: String) -> some View {
        Text(text).font(.system(size: 11, weight: .semibold)).foregroundColor(.secondary).textCase(.uppercase).tracking(0.5)
    }
    
    // Mengubah data kembali ke form saat layar Edit terbuka
    private func loadExistingData() {
        self.title = sopToEdit.title
        self.videoURL = sopToEdit.videoURL ?? ""
        self.fileURL = sopToEdit.fileURL ?? ""
        
        let parts = sopToEdit.description.components(separatedBy: "\n\n### ")
        self.description = parts.first ?? ""
        
        if parts.count > 1 {
            for i in 1..<parts.count {
                let sectionText = parts[i]
                if let newlineIndex = sectionText.firstIndex(of: "\n") {
                    let secTitle = String(sectionText[..<newlineIndex])
                    let secContent = String(sectionText[sectionText.index(after: newlineIndex)...])
                    self.sections.append(SOPSectionInput(title: secTitle.trimmingCharacters(in: .whitespaces), content: secContent.trimmingCharacters(in: .whitespacesAndNewlines)))
                }
            }
        }
    }
    
    private func saveChanges() {
        var combinedDescription = description
        for section in sections {
            if !section.title.isEmpty || !section.content.isEmpty {
                combinedDescription += "\n\n### \(section.title)\n\(section.content)"
            }
        }
        
        // 1. Update data di State agar UI langsung berubah
        sopToEdit.title = title
        sopToEdit.description = combinedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        sopToEdit.videoURL = videoURL.isEmpty ? nil : videoURL
        sopToEdit.fileURL = fileURL.isEmpty ? nil : fileURL
        
        // 2. Update data di Database / ViewModel
        if let index = viewModel.sops.firstIndex(where: { $0.id == sopToEdit.id }) {
            viewModel.sops[index] = sopToEdit
        }
        
        dismiss()
    }
}
