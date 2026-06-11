//
//  EventMember.swift
//  async
//

import Foundation

// MARK: - Struct untuk Riwayat Poin (POIN 8)
struct PointRecord: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var amount: Int
    var notes: String
}

struct EventMember: Identifiable {
    let id = UUID()
    var eventId: UUID
    var userId: UUID
    var role: Role
    var division: String
    
    // MARK: - POIN 8: Data Poin & Riwayat
    var activityPoints: Int = 0
    var pointHistory: [PointRecord] = []
}
