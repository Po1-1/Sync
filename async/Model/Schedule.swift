//
//  Schedule.swift
//  async
//

import Foundation

struct Schedule: Identifiable {
    let id = UUID()
    var eventId: UUID
    var title: String
    var date: Date
    var endDate: Date
    var location: String
    var creatorId: UUID
    var assignedTo: [String]
    var reminder: ReminderFrequency = .off
    
    // MARK: - POIN 9: Wajib Absensi
    var isPresenceRequired: Bool = false
    var attendedMemberIds: [UUID] = []
    var absentMemberIds: [UUID] = []
    var isAttendanceSaved: Bool = false
}
