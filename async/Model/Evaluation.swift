//
//  Evaluation.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 29/04/26.
//

import Foundation

struct Evaluation: Identifiable {
    let id = UUID()
    var eventId: UUID
    var userId: UUID
    var rating: Int
    var feedback: String
    var vendors: String? = nil
    var sponsors: String? = nil
}
