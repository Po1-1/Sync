//
//  ChatMessage.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 29/04/26.
//

import Foundation
import UIKit

// MARK: - Supporting Models untuk Chat

enum AttachmentType {
    case none, photo, document, audio, poll
}

struct PollOption: Identifiable, Equatable {
    let id = UUID()
    var text: String
    var votes: Int = 0
    var hasVoted: Bool = false
}

struct PollData: Equatable {
    var question: String
    var options: [PollOption]
    var totalVotes: Int { options.reduce(0) { $0 + $1.votes } }
}

// MARK: - Main Model ChatMessage

struct ChatMessage: Identifiable {
    let id = UUID()
    var eventId: String
    var senderName: String
    var content: String
    var isGeneral: Bool
    var divisionId: String
    var timestamp: Date = Date()
    
    // Fitur Tambahan Canggih
    var isEdited: Bool = false
    var reactions: [String] = []
    var attachment: AttachmentType = .none
    var pollData: PollData? = nil
    var attachedImage: UIImage? = nil
    var audioFileName: String? = nil
    
    // MARK: - POIN 6: Fitur Efisiensi Data End Panit
    var isImportant: Bool = false
    
    var isEditable: Bool { Date().timeIntervalSince(timestamp) < 900 } // 15 menit batas edit
}
