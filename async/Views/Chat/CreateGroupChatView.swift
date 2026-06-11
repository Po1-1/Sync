import SwiftUI

struct CreateGroupChatView: View {
    var event: Event
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var viewModel: AppViewModel
    
    @State private var groupName: String = ""
    @State private var selectedMemberIds: Set<UUID> = []
    
    var body: some View {
        NavigationStack {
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
                            Button(action: {
                                selectedMemberIds.remove(user.id)
                            }) {
                                HStack {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                    Text(user.name)
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    // Tampilkan Divisi dan Role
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
                                    
                                    // Tampilkan Divisi dan Role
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
            }
            .navigationTitle("Buat Group Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Buat") {
                        createGroup()
                    }
                    .disabled(groupName.isEmpty)
                }
            }
        }
    }
    
    private func createGroup() {
        guard !groupName.isEmpty else { return }
        
        // Auto-include creator if not already there
        var finalIds = Array(selectedMemberIds)
        if let currentUser = viewModel.currentUser, !finalIds.contains(currentUser.id) {
            finalIds.append(currentUser.id)
        }
        
        viewModel.createGroupChat(eventId: event.id, name: groupName, memberIds: finalIds)
        presentationMode.wrappedValue.dismiss()
    }
}
