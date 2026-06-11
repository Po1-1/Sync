//
//  RecapNote.swift
//  async
//
//  Created by Dave on 14/05/26.
//

import Foundation

struct RecapNote: Identifiable, Codable {
    let id: UUID
    let eventID: UUID
    let divisionName: String
    let authorName: String
    let content: String
    let date: Date
}
