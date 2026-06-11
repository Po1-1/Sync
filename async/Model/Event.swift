//
//  Event.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
//

import Foundation

struct Event: Identifiable {
    let id = UUID()
    var name: String
    var joinCode: String
    var ownerId: UUID
    var isProfessional: Bool
    var isEnded: Bool = false
}
