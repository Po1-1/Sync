//
//  ManageDivisionView.swift
//  async
//
//  Updated — Indigo/Purple DS palette (matches DashboardView)
//

import SwiftUI

private enum DivDS {
    static let indigo      = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoMuted = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.10)
    static let purple      = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let danger      = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let border      = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(white: 1, alpha: 0.07) : UIColor(white: 0, alpha: 0.07)
    })
    static let bgElevated  = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.17, green: 0.17, blue: 0.24, alpha: 1)
        : UIColor(red: 0.95, green: 0.95, blue: 0.99, alpha: 1)
    })

    static let brandGradient = LinearGradient(
        colors: [indigo, purple], startPoint: .leading, endPoint: .trailing
    )
}

struct ManageDivisionView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var newDivisionName = ""
    @State private var editingDivision: Division?
    @State private var updatedName = ""

    private var isDuplicate: Bool {
        let trimmed = newDivisionName.trimmingCharacters(in: .whitespaces).lowercased()
        return viewModel.getActiveEventDivisions().contains {
            $0.name.trimmingCharacters(in: .whitespaces).lowercased() == trimmed
        }
    }

    var body: some View {
        List {
            // MARK: Add Section
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        TextField("Nama Divisi (misal: Konsumsi)", text: $newDivisionName)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(DivDS.bgElevated)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(
                                        isDuplicate && !newDivisionName.isEmpty
                                            ? DivDS.danger.opacity(0.40)
                                            : DivDS.indigo.opacity(0.18),
                                        lineWidth: 1
                                    )
                            )

                        Button(action: {
                            let cleanName = newDivisionName.trimmingCharacters(in: .whitespaces)
                            viewModel.addDivision(name: cleanName)
                            newDivisionName = ""
                        }) {
                            ZStack {
                                Circle()
                                    .fill(
                                        (newDivisionName.isEmpty || isDuplicate)
                                            ? AnyShapeStyle(Color(UIColor.systemGray5))
                                            : AnyShapeStyle(DivDS.brandGradient)
                                    )
                                    .frame(width: 40, height: 40)
                                    .shadow(
                                        color: (newDivisionName.isEmpty || isDuplicate) ? .clear : DivDS.indigo.opacity(0.28),
                                        radius: 6, y: 3
                                    )
                                Image(systemName: "plus")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor((newDivisionName.isEmpty || isDuplicate) ? .secondary : .white)
                            }
                        }
                        .disabled(newDivisionName.isEmpty || isDuplicate)
                    }

                    if isDuplicate && !newDivisionName.isEmpty {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.circle.fill")
                                .font(.system(size: 11))
                                .foregroundColor(DivDS.danger)
                            Text("Divisi dengan nama ini sudah ada.")
                                .font(.system(size: 12))
                                .foregroundColor(DivDS.danger)
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.97)))
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
            } header: {
                sectionHeader("Tambah Divisi Baru", icon: "plus.circle.fill")
            }

            // MARK: Division List
            Section {
                let divisions = viewModel.getActiveEventDivisions()
                if divisions.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "rectangle.stack")
                            .foregroundColor(DivDS.indigo.opacity(0.35))
                        Text("Belum ada divisi yang dibuat.")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(divisions) { division in
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(DivDS.indigoMuted)
                                    .frame(width: 38, height: 38)
                                Image(systemName: "rectangle.stack.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(DivDS.brandGradient)
                            }
                            Text(division.name)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.primary)
                            Spacer()
                            Button(action: {
                                editingDivision = division
                                updatedName = division.name
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(DivDS.indigoMuted)
                                        .frame(width: 30, height: 30)
                                    Image(systemName: "pencil")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(DivDS.indigo)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { indexSet in
                        let divs = viewModel.getActiveEventDivisions()
                        indexSet.forEach { viewModel.deleteDivision(divisionId: divs[$0].id) }
                    }
                }
            } header: {
                sectionHeader("Daftar Divisi", icon: "list.bullet")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Manage Divisions")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Edit Nama Divisi", isPresented: Binding(
            get: { editingDivision != nil },
            set: { if !$0 { editingDivision = nil } }
        )) {
            TextField("Nama Baru", text: $updatedName)
            Button("Batal", role: .cancel) { editingDivision = nil }
            Button("Simpan") {
                if let div = editingDivision {
                    viewModel.updateDivision(divisionId: div.id, newName: updatedName.trimmingCharacters(in: .whitespaces))
                }
                editingDivision = nil
            }
        }
    }

    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(DivDS.brandGradient)
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
        }
    }
}
