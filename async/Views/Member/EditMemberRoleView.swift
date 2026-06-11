//
//  EditMemberRoleView.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
//

import SwiftUI

private enum EditRoleDS {
    static let indigo        = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoMuted   = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let purple        = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let warning       = Color(red: 0.97, green: 0.56, blue: 0.18)
    static let danger        = Color(red: 0.94, green: 0.27, blue: 0.27)

    static let bgPrimary     = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1)
        : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1)
    })
    static let bgSurface     = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1)
        : UIColor.white
    })
    static let bgElevated    = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.17, green: 0.17, blue: 0.24, alpha: 1)
        : UIColor(red: 0.95, green: 0.95, blue: 0.99, alpha: 1)
    })
    static let textPrimary   = Color(UIColor.label)
    static let textSecondary = Color(UIColor.secondaryLabel)
    static let textTertiary  = Color(UIColor.tertiaryLabel)
    static let border        = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 1, green: 1, blue: 1, alpha: 0.07)
        : UIColor(red: 0, green: 0, blue: 0, alpha: 0.07)
    })

    static let brandGradient = LinearGradient(
        colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
}

struct EditMemberRoleView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    var member: EventMember
    @State private var selectedRole: Role = .member
    @State private var divisionName: String = "Unassigned"

    var body: some View {
        NavigationStack {
            ZStack {
                EditRoleDS.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {

                        // ── Member card
                        if let user = viewModel.getUser(byId: member.userId) {
                            cardView {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(EditRoleDS.indigoMuted)
                                            .frame(width: 50, height: 50)
                                        Text(String(user.name.prefix(1)).uppercased())
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundStyle(EditRoleDS.brandGradient)
                                    }
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(user.name)
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(EditRoleDS.textPrimary)
                                        Text(user.email)
                                            .font(.system(size: 12))
                                            .foregroundColor(EditRoleDS.textSecondary)
                                    }
                                    Spacer()
                                }
                                .padding(16)
                            }
                        }

                        // ── Role picker
                        VStack(spacing: 12) {
                            sectionHeader(title: "Ubah Role")
                                .frame(maxWidth: .infinity, alignment: .leading)

                            cardView {
                                VStack(spacing: 8) {
                                    roleOption(.member,      label: "Member",      icon: "person.fill",          color: EditRoleDS.indigo)
                                    Divider().background(EditRoleDS.border)
                                    roleOption(.coordinator, label: "Coordinator", icon: "person.badge.key.fill", color: EditRoleDS.warning)
                                    Divider().background(EditRoleDS.border)
                                    roleOption(.owner,       label: "Owner",       icon: "crown.fill",            color: EditRoleDS.purple)
                                }
                                .padding(6)
                            }
                        }

                        // ── Division picker
                        if selectedRole != .owner {
                            VStack(spacing: 12) {
                                sectionHeader(title: "Assign Divisi")
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                cardView {
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("Divisi harus dibuat terlebih dahulu di menu Manage Divisions.")
                                            .font(.system(size: 12))
                                            .foregroundColor(EditRoleDS.textSecondary)
                                            .padding(.horizontal, 4)

                                        Menu {
                                            Button("Unassigned") { divisionName = "Unassigned" }
                                            ForEach(viewModel.getActiveEventDivisions()) { div in
                                                Button(div.name) { divisionName = div.name }
                                            }
                                        } label: {
                                            HStack {
                                                Image(systemName: "rectangle.stack.fill")
                                                    .foregroundStyle(EditRoleDS.brandGradient)
                                                    .font(.system(size: 14))
                                                Text(divisionName)
                                                    .font(.system(size: 15, weight: .medium))
                                                    .foregroundColor(EditRoleDS.textPrimary)
                                                Spacer()
                                                Image(systemName: "chevron.up.chevron.down")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(EditRoleDS.textTertiary)
                                            }
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 12)
                                            .background(EditRoleDS.bgElevated)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .stroke(EditRoleDS.border, lineWidth: 1)
                                            )
                                        }
                                    }
                                    .padding(16)
                                }
                            }
                        } else {
                            cardView {
                                HStack(spacing: 10) {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundColor(EditRoleDS.indigo)
                                        .font(.system(size: 16))
                                    Text("Owner akan memiliki akses ke semua channel General.")
                                        .font(.system(size: 13))
                                        .foregroundColor(EditRoleDS.textSecondary)
                                }
                                .padding(16)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
                .navigationTitle("Edit Anggota")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear {
                    selectedRole = member.role
                    divisionName = member.division
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Batal") { dismiss() }
                            .foregroundColor(.secondary)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Simpan") {
                            let finalDivision = selectedRole == .owner ? "General" : divisionName
                            viewModel.updateMember(memberId: member.id, newRole: selectedRole, newDivision: finalDivision)
                            dismiss()
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(EditRoleDS.indigo)
                    }
                }
            }
        }
    }

    private func roleOption(_ role: Role, label: String, icon: String, color: Color) -> some View {
        Button(action: { withAnimation(.spring(response: 0.25)) { selectedRole = role } }) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(color.opacity(selectedRole == role ? 0.18 : 0.08))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(.system(size: 15, weight: selectedRole == role ? .semibold : .regular))
                    .foregroundColor(selectedRole == role ? EditRoleDS.textPrimary : EditRoleDS.textSecondary)
                Spacer()
                if selectedRole == role {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(color)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // Internal Helper Views to avoid conflicts
    private func cardView<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .background(EditRoleDS.bgSurface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(EditRoleDS.border, lineWidth: 1))
            .shadow(color: EditRoleDS.indigo.opacity(0.06), radius: 10, x: 0, y: 3)
            .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }

    private func sectionHeader(title: String) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2).fill(EditRoleDS.brandGradient).frame(width: 3, height: 16)
            Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(EditRoleDS.textSecondary).textCase(.uppercase).tracking(0.6)
        }
    }
}
