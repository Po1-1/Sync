//
//  TaskItem.swift
//  async
//

import Foundation

// MARK: - Struct untuk Riwayat Revisi Waktu (POIN 4)
struct TaskRevision: Identifiable, Hashable {
    var id = UUID()
    var date: Date
    var notes: String
    var previousStatusStr: String
    var newStatusStr: String
}

struct TaskItem: Identifiable {
    let id = UUID()
    var eventId: UUID
    var title: String
    var deadline: Date
    var assignedTo: String
    var status: TaskStatus
    var reminder: ReminderFrequency
    var proofLinks: [String] = []
    var improvementNotes: String? = nil
    
    // MARK: - POIN 4 & 6: Revisi & Efisiensi
    var revisionHistory: [TaskRevision] = []
    var isImportant: Bool = false
}
