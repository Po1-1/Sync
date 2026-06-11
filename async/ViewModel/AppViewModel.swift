//
//  AppViewModel.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
//

import SwiftUI
import Combine

class AppViewModel: ObservableObject
{
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var registeredUsers: [User] = []
    
    @Published var recapNotes: [RecapNote] = []
    @Published var searchText: String = "" // Poin 3
    
    // Database Dummy
    @Published var events: [Event] = []
    @Published var members: [EventMember] = []
    @Published var divisions: [Division] = []
    @Published var tasks: [TaskItem] = []
    @Published var messages: [ChatMessage] = []
    @Published var schedules: [Schedule] = []
    @Published var groupChats: [GroupChat] = []
    @Published var evaluations: [Evaluation] = []
    @Published var sops: [SOPItem] = []
    @Published var attendanceHistories: [AttendanceRecord] = []
    
    // State Aplikasi Saat Ini
    @Published var activeEvent: Event?
    @Published var currentUserRole: Role = .member
    @Published var currentUserDivision: String = "Unassigned"
    
    @Published var seenReminderIds: [String] = UserDefaults.standard.stringArray(forKey: "seenReminderIds") ?? []
    
    init() {
        // Dummy User 1
        let dummyUser = User(name: "Vanness", email: "vanness@uc.ac.id", password: "123", plan: .professional)
        self.registeredUsers.append(dummyUser)
        
        // Dummy User 2
        let dummyMemberUser = User(name: "Hendra", email: "hendra@uc.ac.id", password: "123", plan: .free)
        self.registeredUsers.append(dummyMemberUser)
        
        let dummyEvent = Event(name: "PRISM 2026", joinCode: "PRISM6", ownerId: dummyUser.id, isProfessional: true)
        self.events.append(dummyEvent)
        
        self.members.append(EventMember(eventId: dummyEvent.id, userId: dummyUser.id, role: .owner, division: "General"))
        self.members.append(EventMember(eventId: dummyEvent.id, userId: dummyMemberUser.id, role: .member, division: "Unassigned"))
    }
    
    var userEvents: [Event] {
        guard let user = currentUser else { return [] }
        let myEventIds = members.filter { $0.userId == user.id }.map { $0.eventId }
        return events.filter { myEventIds.contains($0.id) }
    }
    
    func getRoleString(for event: Event) -> String {
        guard let user = currentUser else { return "Member" }
        if let member = members.first(where: { $0.eventId == event.id && $0.userId == user.id }) {
            switch member.role {
            case .owner: return "Owner"
            case .coordinator: return "Coordinator"
            case .member: return "Member"
            }
        }
        return "Unknown"
    }
    
    func register(name: String, email: String, password: String) -> Bool {
        if registeredUsers.contains(where: { $0.email == email }) {
            return false
        }
        let newUser = User(name: name, email: email, password: password, plan: .professional)
        registeredUsers.append(newUser)
        currentUser = newUser
        isAuthenticated = true
        return true
    }
    
    func login(email: String, password: String) -> Bool {
        if let user = registeredUsers.first(where: { $0.email == email && $0.password == password }) {
            currentUser = user
            isAuthenticated = true
            return true
        }
        return false
    }
    
    func logout() {
        currentUser = nil
        activeEvent = nil
        currentUserRole = .member
        currentUserDivision = "Unassigned"
        isAuthenticated = false
    }
    
    func selectEvent(_ event: Event) {
        activeEvent = event
        if let member = members.first(where: { $0.eventId == event.id && $0.userId == currentUser?.id }) {
            currentUserRole = member.role
            currentUserDivision = member.division
        } else {
            currentUserRole = .member
            currentUserDivision = "Unassigned"
        }
    }
    
    func createEvent(name: String, isProfessional: Bool) {
        guard let user = currentUser else { return }
        let newCode = String(UUID().uuidString.prefix(6)).uppercased()
        let newEvent = Event(name: name, joinCode: newCode, ownerId: user.id, isProfessional: isProfessional)
        events.append(newEvent)
        members.append(EventMember(eventId: newEvent.id, userId: user.id, role: .owner, division: "General"))
        selectEvent(newEvent)
    }
    
    func joinEvent(code: String) -> Bool {
        guard let user = currentUser,
              let event = events.first(where: { $0.joinCode == code }),
              !event.isEnded else {
            return false
        }
        
        if !members.contains(where: { $0.eventId == event.id && $0.userId == user.id }) {
            members.append(EventMember(eventId: event.id, userId: user.id, role: .member, division: "Unassigned"))
        }
        selectEvent(event)
        return true
    }
    
    func getUser(byId id: UUID) -> User? { return registeredUsers.first(where: { $0.id == id }) }
    func getEventMembers() -> [EventMember] {
        guard let event = activeEvent else { return [] }
        return members.filter { $0.eventId == event.id }
    }
    
    func updateMember(memberId: UUID, newRole: Role, newDivision: String) {
        if let index = members.firstIndex(where: { $0.id == memberId }) {
            members[index].role = newRole
            members[index].division = newDivision
            if members[index].userId == currentUser?.id {
                currentUserRole = newRole
                currentUserDivision = newDivision
            }
        }
    }
    func assignMemberToMyDivision(memberId: UUID) {
        if let index = members.firstIndex(where: { $0.id == memberId }) {
            members[index].division = currentUserDivision
        }
    }
    func getEventTasks() -> [TaskItem] {
        guard let event = activeEvent else { return [] }
        return tasks.filter { $0.eventId == event.id }
    }
    
    // MARK: - Event Management Functions
    
    func updateEvent(eventId: UUID, newName: String, isProfessional: Bool) {
        if let index = events.firstIndex(where: { $0.id == eventId }) {
            events[index].name = newName
            events[index].isProfessional = isProfessional
            
            if activeEvent?.id == eventId {
                activeEvent?.name = newName
                activeEvent?.isProfessional = isProfessional
            }
        }
    }
    
    func deleteEvent(eventId: UUID) {
        events.removeAll { $0.id == eventId }
        members.removeAll { $0.eventId == eventId }
        if activeEvent?.id == eventId {
            activeEvent = nil
        }
    }
    
    // MARK: - Update Task (Untuk menyimpan revisi)
        func updateTask(_ updatedTask: TaskItem) {
            if let index = tasks.firstIndex(where: { $0.id == updatedTask.id }) {
                tasks[index] = updatedTask
            }
        }
    
    
    // MARK: - POIN 6: Fungsi End Panitia & Hapus Data Tidak Penting
    func endEvent(eventId: UUID) {
        if let index = events.firstIndex(where: { $0.id == eventId }) {
            events[index].isEnded = true
            
            if activeEvent?.id == eventId {
                activeEvent?.isEnded = true
            }
            
            // Hapus task yang tidak penting
            tasks.removeAll { $0.eventId == eventId && !$0.isImportant }
            
            // Hapus chat yang tidak penting (misal chat biasa, sisakan pengumuman)
            messages.removeAll { $0.eventId == eventId.uuidString && !($0.content.localizedCaseInsensitiveContains("PENGUMUMAN")) }
        }
    }
    
    func getEventDivisions() -> [String] {
        guard let event = activeEvent else { return [] }
        let divs = members.filter { $0.eventId == event.id && $0.division != "Unassigned" && $0.division != "General" }.map { $0.division }
        return Array(Set(divs)).sorted()
    }
    
    func addDivision(name: String) {
        guard let eventId = activeEvent?.id else { return }
        let isExist = divisions.contains {
            $0.eventId == eventId && $0.name.lowercased() == name.lowercased()
        }
        
        if !isExist && !name.isEmpty {
            let newDiv = Division(eventId: eventId, name: name)
            divisions.append(newDiv)
        }
    }
    
    func updateDivision(divisionId: UUID, newName: String) {
        if let index = divisions.firstIndex(where: { $0.id == divisionId }) {
            let oldName = divisions[index].name
            divisions[index].name = newName
            
            for i in 0..<members.count {
                if members[i].eventId == activeEvent?.id && members[i].division == oldName {
                    members[i].division = newName
                }
            }
        }
    }
    
    func deleteDivision(divisionId: UUID) {
        if let index = divisions.firstIndex(where: { $0.id == divisionId }) {
            let divName = divisions[index].name
            divisions.remove(at: index)
            
            for i in 0..<members.count {
                if members[i].division == divName {
                    members[i].division = "Unassigned"
                }
            }
        }
    }
    
    func getActiveEventDivisions() -> [Division] {
        guard let eventId = activeEvent?.id else { return [] }
        return divisions.filter { $0.eventId == eventId }
    }
    
    func getEventProgress() -> Double {
        let eventTasks = getEventTasks()
        guard !eventTasks.isEmpty else { return 0.0 }
        let doneTasks = eventTasks.filter { $0.status == .done }.count
        return Double(doneTasks) / Double(eventTasks.count)
    }
    
    func getEligibleAssignees() -> [User] {
        let eventMembers = getEventMembers()
        var eligibleMembers: [EventMember] = []
        
        if currentUserRole == .owner {
            eligibleMembers = eventMembers.filter { $0.role == .coordinator }
        } else if currentUserRole == .coordinator {
            eligibleMembers = eventMembers.filter { $0.role == .member && $0.division == currentUserDivision }
        }
        
        return eligibleMembers.compactMap { getUser(byId: $0.userId) }
    }
    
    func requestProfessionalPlanPayment(completion: @escaping (String?) -> Void) {
        MidtransService.shared.fetchToken(amount: 50000) { token in
            DispatchQueue.main.async {
                completion(token)
            }
        }
    }

    // MARK: - POIN 5: Data Kalender Global
    var globalSchedules: [Schedule] {
        return schedules
    }

    // MARK: - POIN 7: Grouping Event berdasarkan Role
    var groupedEvents: [String: [Event]] {
        return Dictionary(grouping: userEvents) { event in
            return getRoleString(for: event)
        }
    }

    // MARK: - Group Chat Methods
    func createGroupChat(eventId: UUID, name: String, memberIds: [UUID]) {
        let newGroup = GroupChat(eventId: eventId, name: name, memberIds: memberIds)
        groupChats.append(newGroup)
    }

    func updateGroupChat(groupId: UUID, name: String, memberIds: [UUID]) {
        if let index = groupChats.firstIndex(where: { $0.id == groupId }) {
            groupChats[index].name = name
            groupChats[index].memberIds = memberIds
        }
    }

    func deleteGroupChat(groupId: UUID) {
        groupChats.removeAll { $0.id == groupId }
        // Clean up messages related to this group optionally
    }

    // MARK: - POIN 8: Tambah Poin
    func addPoints(amount: Int, to userId: UUID, in eventId: UUID) {
        if let mIdx = members.firstIndex(where: { $0.eventId == eventId && $0.userId == userId }) {
            members[mIdx].activityPoints += amount
        }
        
        if currentUser?.id == userId {
            currentUser?.globalPoints += amount
            
            if let uIdx = registeredUsers.firstIndex(where: { $0.id == userId }) {
                registeredUsers[uIdx].globalPoints += amount
            }
        }
    }
    
    func markAsSeen(id: String) {
            if !seenReminderIds.contains(id) {
                seenReminderIds.append(id)
                UserDefaults.standard.set(seenReminderIds, forKey: "seenReminderIds")
            }
        }
}
