//
//  SubmitTaskView.swift
//  async
//

import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct SubmitTaskView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    var task: TaskItem

    @State private var submissionType = "Link"
    @State private var inputLink      = ""
    @State private var uploadedItems: [String] = []
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showingFilePicker = false
    
    // FIX Read Only: Form TETAP BISA diisi jika task telat (Overdue). Hanya dikunci jika Done atau Event Ended.
    var isOverdue: Bool { Date() > task.deadline && task.status != .done }
    var isReadOnly: Bool { task.status == .done || (viewModel.activeEvent?.isEnded ?? false) }

    private let indigo = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple = Color(red: 0.58, green: 0.28, blue: 0.90)
    private let danger = Color(red: 0.94, green: 0.27, blue: 0.27)

    var body: some View {
        NavigationStack {
            Form {
                if !task.revisionHistory.isEmpty {
                    Section(header: formHeader("Riwayat Revisi")) {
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

                Section(header: formHeader("Tugas")) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(isOverdue ? danger.opacity(0.10) : indigo.opacity(0.10))
                                .frame(width: 38, height: 38)
                            Image(systemName: isOverdue ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(isOverdue ? danger : indigo)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(task.title).font(.system(size: 15, weight: .semibold))
                            Text("Deadline: \(task.deadline, style: .date) \(task.deadline, style: .time)")
                                .font(.caption).foregroundColor(isOverdue ? danger : .secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                if let notes = task.improvementNotes {
                    Section(header: formHeader("Catatan Tambahan / Lama")) {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(Color(red: 0.97, green: 0.56, blue: 0.18))
                                .font(.system(size: 14))
                                .padding(.top, 2)
                            Text(notes)
                                .font(.system(size: 14))
                                .foregroundColor(Color(red: 0.97, green: 0.56, blue: 0.18))
                                .italic()
                        }
                    }
                }

                Section(header: formHeader("Metode Bukti")) {
                    Picker("Metode", selection: $submissionType) {
                        Text("Tautkan Link").tag("Link")
                        Text("Upload File / Foto").tag("File")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .disabled(isReadOnly)
                }

                Section(header: formHeader(submissionType == "Link" ? "Masukkan Link" : "Pilih Dokumen")) {
                    if submissionType == "Link" {
                        HStack(spacing: 10) {
                            Image(systemName: "link")
                                .foregroundColor(indigo.opacity(0.50))
                                .font(.system(size: 14))
                            TextField("https://...", text: $inputLink)
                                .keyboardType(.URL)
                                .autocapitalization(.none)
                                .disabled(isReadOnly)
                            
                            Button("Tambah") {
                                uploadedItems.append(inputLink)
                                inputLink = ""
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(inputLink.isEmpty || isReadOnly
                                ? AnyShapeStyle(Color.secondary)
                                : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                            )
                            .disabled(inputLink.isEmpty || isReadOnly)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 14) {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                                Label("Tambah Foto dari Galeri", systemImage: "photo.on.rectangle.angled")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(isReadOnly ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)))
                            }
                            .disabled(isReadOnly)
                            .onChange(of: selectedPhotoItem) { _, newValue in
                                if newValue != nil {
                                    uploadedItems.append("File: IMG_\(Int.random(in: 1000...9999)).jpg")
                                    selectedPhotoItem = nil
                                }
                            }
                            Divider()
                            Button(action: { showingFilePicker = true }) {
                                Label("Tambah Dokumen (PDF, Word, dll)", systemImage: "doc.fill")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(isReadOnly ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)))
                            }
                            .disabled(isReadOnly)
                            .fileImporter(isPresented: $showingFilePicker, allowedContentTypes: [.item], allowsMultipleSelection: false) { result in
                                if case .success(let urls) = result, let url = urls.first {
                                    uploadedItems.append("File: \(url.lastPathComponent)")
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                if !uploadedItems.isEmpty {
                    Section(header: formHeader("Bukti yang Akan Dikirim")) {
                        ForEach(uploadedItems, id: \.self) { item in
                            HStack(spacing: 10) {
                                Image(systemName: item.hasPrefix("File:") ? "doc.text.fill" : "link")
                                    .foregroundColor(indigo.opacity(0.55))
                                    .font(.system(size: 13))
                                Text(item)
                                    .font(.system(size: 14))
                                    .lineLimit(1)
                                    .foregroundColor(.primary)
                                Spacer()
                                
                                if !isReadOnly {
                                    Button(action: {
                                        if let i = uploadedItems.firstIndex(of: item) { uploadedItems.remove(at: i) }
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(Color.secondary.opacity(0.50))
                                            .font(.system(size: 16))
                                    }
                                    .buttonStyle(BorderlessButtonStyle())
                                }
                            }
                        }
                    }
                }

                Section {
                    Button(action: {
                        if let i = viewModel.tasks.firstIndex(where: { $0.id == task.id }) {
                            viewModel.tasks[i].proofLinks     = uploadedItems
                            viewModel.tasks[i].status         = .done
                            viewModel.tasks[i].improvementNotes = nil
                        }
                        dismiss()
                    }) {
                        HStack {
                            Spacer()
                            Label(isReadOnly ? "Tugas Sudah Disubmit" : (isOverdue ? "Submit Terlambat" : "Submit & Tandai Selesai"),
                                  systemImage: isReadOnly ? "checkmark.circle.fill" : (isOverdue ? "exclamationmark.triangle.fill" : "checkmark.circle.fill"))
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(uploadedItems.isEmpty || isReadOnly
                                    ? AnyShapeStyle(Color.secondary)
                                    : AnyShapeStyle(LinearGradient(colors: [isOverdue ? danger : indigo, isOverdue ? danger : purple], startPoint: .leading, endPoint: .trailing))
                                )
                            Spacer()
                        }
                    }
                    .disabled(uploadedItems.isEmpty || isReadOnly)
                }
            }
            .navigationTitle("Submit Tugas")
            .onAppear { uploadedItems = task.proofLinks }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(isReadOnly ? "Tutup" : "Batal") { dismiss() }.foregroundColor(.secondary)
                }
            }
        }
    }

    private func formHeader(_ text: String) -> some View {
        Text(text).font(.system(size: 11, weight: .semibold))
            .foregroundColor(.secondary).textCase(.uppercase).tracking(0.5)
    }
}
