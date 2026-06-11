//
//  SOPDetailView.swift
//  async
//
//  Updated — Indigo/Purple DS palette (matches DashboardView)
//

import SwiftUI

struct SOPDetailView: View {
    @EnvironmentObject var viewModel: AppViewModel
    
    // Menggunakan @State agar tampilan langsung ter-update setelah di-edit
    @State var sop: SOPItem
    @State private var showEditSheet = false

    private let indigo     = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple     = Color(red: 0.58, green: 0.28, blue: 0.90)
    private let indigoMuted = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.10)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // 1. Title block
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(indigoMuted)
                            .frame(width: 48, height: 48)
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                    }
                    Text(sop.title)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                }

                Divider()

                // 2. Memecah Deskripsi & Dynamic Sections
                let parsedData = parseDescription(sop.description)
                
                // --- Deskripsi Utama ---
                if !parsedData.main.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(LinearGradient(colors: [indigo, purple], startPoint: .top, endPoint: .bottom))
                                .frame(width: 3, height: 16)
                            Text("Deskripsi")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                                .tracking(0.6)
                        }
                        Text(parsedData.main)
                            .font(.system(size: 15))
                            .lineSpacing(5)
                            .foregroundColor(.primary)
                    }
                }
                
                // --- Dynamic Sections ---
                if !parsedData.sections.isEmpty {
                    ForEach(parsedData.sections, id: \.title) { section in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(LinearGradient(colors: [indigo, purple], startPoint: .top, endPoint: .bottom))
                                    .frame(width: 3, height: 16)
                                Text(section.title)
                                    .font(.system(size: 15, weight: .bold)) // BOLD DISINI
                                    .foregroundColor(indigo) // Warna khusus agar lebih rapi
                            }
                            .padding(.top, 10)
                            
                            Text(section.content)
                                .font(.system(size: 15))
                                .lineSpacing(5)
                                .foregroundColor(.primary)
                        }
                    }
                }

                // 3. Attachments
                if sop.videoURL != nil || sop.fileURL != nil {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(LinearGradient(colors: [indigo, purple], startPoint: .top, endPoint: .bottom))
                                .frame(width: 3, height: 16)
                            Text("Lampiran")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                                .tracking(0.6)
                        }
                        .padding(.top, 10)

                        if let video = sop.videoURL {
                            Link(destination: URL(string: video.contains("http") ? video : "https://\(video)") ?? URL(string: "https://youtube.com")!) {
                                HStack(spacing: 10) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(indigoMuted)
                                            .frame(width: 36, height: 36)
                                        Image(systemName: "play.circle.fill")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(
                                                LinearGradient(colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                                            )
                                    }
                                    Text("Tonton Video Tutorial")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(indigo)
                                    Spacer()
                                    Image(systemName: "arrow.up.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(indigo.opacity(0.6))
                                }
                                .padding(14)
                                .background(indigoMuted)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(indigo.opacity(0.18), lineWidth: 1)
                                )
                            }
                        }

                        if let file = sop.fileURL {
                            Link(destination: URL(string: file.contains("http") ? file : "https://\(file)") ?? URL(string: "https://google.com")!) {
                                HStack(spacing: 10) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(indigoMuted)
                                            .frame(width: 36, height: 36)
                                        Image(systemName: "doc.fill")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(
                                                LinearGradient(colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                                            )
                                    }
                                    Text("Buka Dokumen SOP")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(indigo)
                                    Spacer()
                                    Image(systemName: "arrow.up.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(indigo.opacity(0.6))
                                }
                                .padding(14)
                                .background(indigoMuted)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(indigo.opacity(0.18), lineWidth: 1)
                                )
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding(20)
        }
        .navigationTitle("Detail SOP")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // FITUR EDIT KHUSUS OWNER
            if viewModel.currentUserRole == .owner {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showEditSheet = true
                    }
                    .fontWeight(.bold)
                    .foregroundColor(indigo)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditSOPView(sopToEdit: $sop)
        }
    }
    
    // MARK: - HELPER: Parser Custom
    // Fungsi ini memecah teks gabungan kembali menjadi Deskripsi Utama & Array of Sections
    private func parseDescription(_ text: String) -> (main: String, sections: [(title: String, content: String)]) {
        let parts = text.components(separatedBy: "\n\n### ")
        
        var mainDesc = ""
        var sections: [(title: String, content: String)] = []
        
        if let firstPart = parts.first {
            mainDesc = firstPart
        }
        
        if parts.count > 1 {
            for i in 1..<parts.count {
                let sectionText = parts[i]
                if let newlineIndex = sectionText.firstIndex(of: "\n") {
                    let title = String(sectionText[..<newlineIndex])
                    let content = String(sectionText[sectionText.index(after: newlineIndex)...])
                    sections.append((title: title.trimmingCharacters(in: .whitespaces), content: content.trimmingCharacters(in: .whitespacesAndNewlines)))
                } else {
                    sections.append((title: sectionText, content: ""))
                }
            }
        }
        return (mainDesc, sections)
    }
}
