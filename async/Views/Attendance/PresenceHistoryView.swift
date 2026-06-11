import SwiftUI

struct PresenceHistoryView: View {
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        List {
            let histories = viewModel.attendanceHistories.filter {
                $0.eventId == viewModel.activeEvent?.id
            }.sorted { $0.date > $1.date } // Terbaru di atas
            
            if histories.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Belum ada histori absensi.")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 40)
                .listRowBackground(Color.clear)
            } else {
                ForEach(histories) { record in
                    HistoryRecordRowView(record: record)
                }
            }
        }
        .navigationTitle("Presence History")
        .navigationBarTitleDisplayMode(.inline)
    }
}
