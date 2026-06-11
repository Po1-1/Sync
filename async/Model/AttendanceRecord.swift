import Foundation

struct AttendanceRecord: Identifiable {
    let id = UUID()
    var eventId: UUID
    var scheduleId: UUID?
    var name: String
    var date: Date
    var attendedMemberIds: [UUID]
    var targetMemberIds: [UUID]
    
    // Properti baru untuk menyimpan jam dan tanggal absensi
    var attendanceTimes: [UUID: Date] = [:]
}
