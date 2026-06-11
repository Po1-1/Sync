//
//  MemberDetailView.swift
//  async
//

import SwiftUI

struct MemberDetailView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    var member: EventMember
    var user: User
    
    @State private var showingAddPoints = false
    @State private var pointsToAdd = ""
    @State private var pointsNote = ""
    @State private var showingEditRole = false
    
    // Live update for member data
    var currentMember: EventMember {
        viewModel.members.first(where: { $0.id == member.id }) ?? member
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // MARK: - Header Profile
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.15))
                            .frame(width: 80, height: 80)
                        Text(String(user.name.prefix(1)).uppercased())
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color(red: 0.29, green: 0.34, blue: 0.90))
                    }
                    VStack(spacing: 4) {
                        Text(user.name).font(.title2).bold()
                        Text(user.email).foregroundColor(.secondary)
                        
                        Text("\(roleString(for: currentMember.role)) - \(currentMember.division)")
                            .font(.caption).bold()
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(Color(red: 0.58, green: 0.28, blue: 0.90).opacity(0.15))
                            .foregroundColor(Color(red: 0.58, green: 0.28, blue: 0.90))
                            .clipShape(Capsule())
                    }
                }
                .padding(.top, 20)
                
                // MARK: - Section Points
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Poin Keaktifan").font(.headline)
                        Spacer()
                        Text("\(currentMember.activityPoints) Pts")
                            .font(.title3).bold().foregroundColor(Color(red: 0.13, green: 0.73, blue: 0.53))
                    }
                    
                    if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                        Button(action: { showingAddPoints = true }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Tambah Poin")
                            }
                            .frame(maxWidth: .infinity)
                            .padding().background(Color(red: 0.29, green: 0.34, blue: 0.90))
                            .foregroundColor(.white).cornerRadius(12)
                        }
                    }
                    
                    // History Poin
                    if !currentMember.pointHistory.isEmpty {
                        Text("Riwayat Poin").font(.subheadline).foregroundColor(.secondary).padding(.top, 8)
                        ForEach(currentMember.pointHistory.sorted(by: { $0.date > $1.date })) { record in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(record.notes).font(.system(size: 14, weight: .medium))
                                    Text(record.date, style: .date).font(.caption).foregroundColor(.gray)
                                }
                                Spacer()
                                Text("+\(record.amount)").font(.system(size: 14, weight: .bold)).foregroundColor(.green)
                            }
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
                .background(Color(UIColor.systemGroupedBackground))
                .cornerRadius(16)
                .padding(.horizontal)
            }
        }
        .navigationTitle("Detail Anggota")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Edit button on the top right (Only for Owner and not themselves)
            if viewModel.currentUserRole == .owner && currentMember.userId != viewModel.currentUser?.id {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingEditRole = true }) {
                        Text("Edit").fontWeight(.semibold)
                    }
                }
            }
        }
        // MARK: - Modals (Sheet & Alert)
        .sheet(isPresented: $showingAddPoints) {
            NavigationStack {
                Form {
                    Section(header: Text("Detail Tambah Poin")) {
                        TextField("Jumlah Poin (Contoh: 15)", text: $pointsToAdd)
                            .keyboardType(.numberPad)
                        TextField("Alasan Pemberian Poin", text: $pointsNote)
                    }
                }
                .navigationTitle("Beri Tambahan Poin")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Batal") { showingAddPoints = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Simpan") {
                            if let amount = Int(pointsToAdd), let mIdx = viewModel.members.firstIndex(where: { $0.id == currentMember.id }) {
                                viewModel.members[mIdx].activityPoints += amount
                                viewModel.members[mIdx].pointHistory.append(PointRecord(date: Date(), amount: amount, notes: pointsNote))
                            }
                            showingAddPoints = false
                            pointsToAdd = ""
                            pointsNote = ""
                        }
                        .disabled(pointsToAdd.isEmpty || pointsNote.isEmpty)
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditRole) {
            EditMemberRoleView(member: currentMember)
        }
    }
    
    private func roleString(for role: Role) -> String {
        switch role {
        case .owner: return "Owner"
        case .coordinator: return "Coordinator"
        case .member: return "Member"
        }
    }
}
