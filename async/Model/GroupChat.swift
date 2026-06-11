import Foundation

struct GroupChat: Identifiable, Hashable {
    let id: UUID
    let eventId: UUID
    var name: String
    var memberIds: [UUID]
    var createdAt: Date
    
    init(id: UUID = UUID(), eventId: UUID, name: String, memberIds: [UUID] = [], createdAt: Date = Date()) {
        self.id = id
        self.eventId = eventId
        self.name = name
        self.memberIds = memberIds
        self.createdAt = createdAt
    }
}
