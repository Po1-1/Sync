//
//  EventGroupChatListView.swift
//  async
//

import SwiftUI

struct EventGroupChatListView: View {
    var event: Event
    @EnvironmentObject var viewModel: AppViewModel
    
    @State private var showingCreateGroup = false
    @State private var editGroupId: UUID? = nil
    
    // State baru untuk alert konfirmasi hapus via context menu
    @State private var groupToDelete: GroupChat? = nil
    
    private var localRole: Role {
        let currentMember = viewModel.members.first(where: { $0.eventId == event.id && $0.userId == viewModel.currentUser?.id })
        return currentMember?.role ?? .member
    }
    
    // FIX: Hanya member yang di-invite yang bisa melihat (Independent Group Chat)
    private var visibleGroups: [GroupChat] {
        viewModel.groupChats.filter { group in
            guard group.eventId == event.id else { return false }
            if let currentUser = viewModel.currentUser {
                return group.memberIds.contains(currentUser.id)
            }
            return false
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                ChatDS.bgPrimary.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        NavigationLink(destination: ChatDetailView(event: event, chatType: "AI").id("AI")) {
                            HStack(spacing: 14) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 16))
                                    .foregroundStyle(ChatDS.aiGradient)
                                    .frame(width: 24)
                                Text("AI Assistant")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.secondary.opacity(0.6))
                            }
                            .padding(.vertical, 14).padding(.horizontal, 20)
                            .background(ChatDS.bgSurface)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Divider().background(ChatDS.border)
                        
                        if visibleGroups.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "bubble.left.and.exclamationmark.bubble.right")
                                    .font(.system(size: 32))
                                    .foregroundColor(.gray.opacity(0.5))
                                Text("Belum ada Group Chat yang tersedia untuk Anda.")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 40)
                        } else {
                            ForEach(visibleGroups) { group in
                                GroupChatRowView(
                                    group: group,
                                    event: event,
                                    localRole: localRole,
                                    editGroupId: $editGroupId,
                                    groupToDelete: $groupToDelete
                                )
                                Divider().background(ChatDS.border)
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(ChatDS.border, lineWidth: 1))
                    .padding(.horizontal, 16).padding(.top, 16)
                }
            }
            .navigationTitle(event.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if localRole == .owner || localRole == .coordinator {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingCreateGroup = true }) {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(ChatDS.indigo)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingCreateGroup) {
                CreateGroupChatView(event: event)
            }
            // Alert Hapus Grup dari Context Menu
            .alert("Hapus Group Chat?", isPresented: Binding(
                get: { groupToDelete != nil },
                set: { if !$0 { groupToDelete = nil } }
            )) {
                Button("Batal", role: .cancel) { }
                Button("Hapus", role: .destructive) {
                    if let g = groupToDelete { viewModel.deleteGroupChat(groupId: g.id) }
                }
            } message: {
                Text("Semua riwayat percakapan di dalam grup ini akan dihapus secara permanen.")
            }
            .background(
                NavigationLink(
                    isActive: Binding(
                        get: { editGroupId != nil },
                        set: { if !$0 { editGroupId = nil } }
                    ),
                    destination: {
                        if let id = editGroupId {
                            EditGroupChatView(event: event, groupId: id)
                                .id(id)
                        } else {
                            EmptyView()
                        }
                    },
                    label: { EmptyView() }
                )
            )
        }
    }
}

// MARK: - Subviews

struct GroupChatRowView: View {
    var group: GroupChat
    var event: Event
    var localRole: Role
    @Binding var editGroupId: UUID?
    @Binding var groupToDelete: GroupChat?
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        NavigationLink(destination: ChatDetailView(event: event, chatType: group.id.uuidString).id(group.id.uuidString)) {
            HStack(spacing: 14) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(ChatDS.brandGradient)
                    .frame(width: 24)
                VStack(alignment: .leading) {
                    Text(group.name)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.primary)
                    Text("\(group.memberIds.count) Members")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary.opacity(0.6))
            }
            .padding(.vertical, 14).padding(.horizontal, 20)
            .background(ChatDS.bgSurface)
        }
        .buttonStyle(PlainButtonStyle())
        .contextMenu {
            if localRole == .owner || localRole == .coordinator {
                Button {
                    editGroupId = group.id
                } label: {
                    Label("Edit Group", systemImage: "pencil")
                }
                
                Button(role: .destructive) {
                    groupToDelete = group
                } label: {
                    Label("Delete Group", systemImage: "trash")
                }
            }
        }
    }
}
