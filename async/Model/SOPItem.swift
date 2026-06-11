//
//  SOPItem.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 29/04/26.
//

import Foundation

struct SOPItem: Identifiable {
    let id = UUID()
    var eventId: UUID
    var title: String
    var description: String
    var videoURL: String? // Opsional
    var fileURL: String?  // Opsional
}
