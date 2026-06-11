//
//  EditGroupChatView.swift
//  async
//

import SwiftUI

struct EditGroupChatView: View {
    var event: Event
    var groupId: UUID
    
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var viewModel: AppViewModel
    
    @State private var groupName: String = ""
    @State private var selectedMemberIds: Set<UUID> = []
    
    // State baru untuk Alert Hapus Grup
    @State private var showingDeleteAlert = false
    
    var body: some View {
        Form {
            Section(header: Text("Informasi Grup")) {
                TextField("Nama Group Chat", text: $groupName)
            }
            
            let allMembers = viewModel.members.filter { $0.eventId == event.id }
            let availableUsers = allMembers.compactMap { member in
                viewModel.registeredUsers.first(where: { $0.id == member.userId })
            }
            
            let inGroup = availableUsers.filter { selectedMemberIds.contains($0.id) }
            let notInGroup = availableUsers.filter { !selectedMemberIds.contains($0.id) }
            
            Section(header: Text("Di Dalam Grup (\(inGroup.count))")) {
                if inGroup.isEmpty {
                    Text("Belum ada member yang dipilih")
                        .foregroundColor(.secondary)
                        .italic()
                } else {
                    ForEach(inGroup) { user in
                        let isMe = user.id == viewModel.currentUser?.id
                        
                        Button(action: {
                            if !isMe {
                                selectedMemberIds.remove(user.id)
                            }
                        }) {
                            HStack {
                                Image(systemName: isMe ? "minus.circle" : "minus.circle.fill")
                                    .foregroundColor(isMe ? .gray : .red)
                                
                                Text(user.name + (isMe ? " (Anda)" : ""))
                                    .foregroundColor(isMe ? .gray : .primary)
                                
                                Spacer()
                                
                                if let memberInfo = allMembers.first(where: { $0.userId == user.id }) {
                                    let roleStr = memberInfo.role == .owner ? "Owner" : (memberInfo.role == .coordinator ? "Coordinator" : "Member")
                                    Text("\(memberInfo.division) • \(roleStr)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .disabled(isMe)
                    }
                }
            }
            
            Section(header: Text("Belum Masuk (\(notInGroup.count))")) {
                if notInGroup.isEmpty {
                    Text("Semua member telah masuk")
                        .foregroundColor(.secondary)
                        .italic()
                } else {
                    ForEach(notInGroup) { user in
                        Button(action: {
                            selectedMemberIds.insert(user.id)
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.green)
                                Text(user.name)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                if let memberInfo = allMembers.first(where: { $0.userId == user.id }) {
                                    let roleStr = memberInfo.role == .owner ? "Owner" : (memberInfo.role == .coordinator ? "Coordinator" : "Member")
                                    Text("\(memberInfo.division) • \(roleStr)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            
            Section {
                Button(role: .destructive, action: {
                    showingDeleteAlert = true
                }) {
                    HStack {
                        Spacer()
                        Text("Delete Group Chat")
                            .fontWeight(.bold)
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("Ubah Group Chat")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadData()
        }
        .onChange(of: groupId) { _ in
            loadData()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Simpan") {
                    updateGroup()
                }
                .disabled(groupName.isEmpty)
            }
        }
        // Menambahkan alert konfirmasi hapus
        .alert("Hapus Group Chat?", isPresented: $showingDeleteAlert) {
            Button("Batal", role: .cancel) { }
            Button("Hapus", role: .destructive) {
                viewModel.deleteGroupChat(groupId: groupId)
                presentationMode.wrappedValue.dismiss()
            }
        } message: {
            Text("Aksi ini tidak bisa dikembalikan dan semua riwayat pesan akan terhapus.")
        }
    }
    
    private func loadData() {
        if let group = viewModel.groupChats.first(where: { $0.id == groupId }) {
            groupName = group.name
            selectedMemberIds = Set(group.memberIds)
        }
    }
    
    private func updateGroup() {
        guard !groupName.isEmpty else { return }
        var finalIds = Array(selectedMemberIds)
        if let currentUser = viewModel.currentUser, !finalIds.contains(currentUser.id) {
            finalIds.append(currentUser.id)
        }
        viewModel.updateGroupChat(groupId: groupId, name: groupName, memberIds: finalIds)
        presentationMode.wrappedValue.dismiss()
    }
}
