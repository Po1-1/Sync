//
//  ManageMembersView.swift
//  async
//

import SwiftUI

struct ManageMembersView: View {
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        NavigationStack {
            List {
                let members = viewModel.getEventMembers()
                
                // Urutkan: Owner paling atas, lalu Coordinator, baru Member
                let sortedMembers = members.sorted { m1, m2 in
                    if m1.role == .owner { return true }
                    if m2.role == .owner { return false }
                    if m1.role == .coordinator && m2.role == .member { return true }
                    if m1.role == .member && m2.role == .coordinator { return false }
                    return m1.division < m2.division
                }
                
                if sortedMembers.isEmpty {
                    Text("Belum ada anggota yang bergabung.").foregroundColor(.secondary)
                } else {
                    ForEach(sortedMembers) { member in
                        if let user = viewModel.getUser(byId: member.userId) {
                            NavigationLink(destination: MemberDetailView(member: member, user: user)) {
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.15))
                                            .frame(width: 44, height: 44)
                                        Text(String(user.name.prefix(1)).uppercased())
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(Color(red: 0.29, green: 0.34, blue: 0.90))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(user.name)
                                            .font(.headline)
                                        
                                        HStack {
                                            // FIX: Menggunakan roleString, bukan rawValue
                                            Text(roleString(for: member.role).uppercased())
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(roleColor(member.role))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(roleColor(member.role).opacity(0.15))
                                                .clipShape(Capsule())
                                            
                                            Text(member.division)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Daftar Anggota")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func roleString(for role: Role) -> String {
        switch role {
        case .owner: return "Owner"
        case .coordinator: return "Coordinator"
        case .member: return "Member"
        }
    }
    
    private func roleColor(_ role: Role) -> Color {
        switch role {
        case .owner: return Color(red: 0.58, green: 0.28, blue: 0.90) // Purple
        case .coordinator: return Color(red: 0.97, green: 0.56, blue: 0.18) // Warning/Orange
        case .member: return Color(red: 0.29, green: 0.34, blue: 0.90) // Indigo
        }
    }
}
