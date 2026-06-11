import SwiftUI

struct HistoryRecordRowView: View {
    let record: AttendanceRecord
    
    var body: some View {
        NavigationLink(destination: HistoryDetailView(record: record)) {
            VStack(alignment: .leading, spacing: 6) {
                Text(record.name)
                    .font(.system(size: 16, weight: .bold))
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                    Text(record.date, style: .date)
                    Text(" • ")
                    Image(systemName: "clock")
                    Text(record.date, style: .time)
                }
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                
                HStack {
                    Text("Hadir: \(record.attendedMemberIds.count) / \(record.targetMemberIds.count)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

struct HistoryDetailView: View {
    @EnvironmentObject var viewModel: AppViewModel
    let record: AttendanceRecord
    
    var body: some View {
        List {
            let presentCount = record.attendedMemberIds.count
            
            Section(header: Text("Detail Kehadiran")) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(record.name)
                        .font(.headline)
                    Text("\(record.date.formatted())")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text("Total Hadir: \(presentCount)")
                        Spacer()
                        Text("Tidak Hadir: \(record.targetMemberIds.count - presentCount)")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .padding(.top, 4)
                }
                .padding(.vertical, 4)
            }
            
            Section(header: Text("Anggota Hadir (\(presentCount))")) {
                let presentMembers = record.targetMemberIds.filter { record.attendedMemberIds.contains($0) }
                if presentMembers.isEmpty {
                    Text("Tidak ada yang hadir").foregroundColor(.secondary)
                } else {
                    ForEach(presentMembers, id: \.self) { uid in
                        if let user = viewModel.getUser(byId: uid) {
                            HStack {
                                Text(user.name)
                                    .font(.system(size: 15))
                                Spacer()
                                
                                // Menampilkan waktu spesifik anggota ini hadir
                                if let time = record.attendanceTimes[uid] {
                                    Text(time.formatted(date: .omitted, time: .shortened))
                                        .font(.system(size: 13))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            
            Section(header: Text("Anggota Tidak Hadir")) {
                let absentMembers = record.targetMemberIds.filter { !record.attendedMemberIds.contains($0) }
                if absentMembers.isEmpty {
                    Text("Semua anggota hadir").foregroundColor(.secondary)
                } else {
                    ForEach(absentMembers, id: \.self) { uid in
                        if let user = viewModel.getUser(byId: uid) {
                            Text(user.name)
                                .font(.system(size: 15))
                        }
                    }
                }
            }
        }
        .navigationTitle("Detail History")
        .navigationBarTitleDisplayMode(.inline)
    }
}
