import SwiftUI
import CoreImage.CIFilterBuiltins

struct AttendanceCheckView: View {
    @EnvironmentObject var viewModel: AppViewModel
    let scheduleId: UUID
    
    @State private var showingAlert = false
    @State private var selectedUser: UUID?
    @Environment(\.presentationMode) var presentationMode
    
    // State baru untuk UI tracking waktu dan pencarian
    @State private var attendanceTimes: [UUID: Date] = [:]
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            if let index = viewModel.schedules.firstIndex(where: { $0.id == scheduleId }) {
                let schedule = viewModel.schedules[index]
                
                VStack(spacing: 0) {
                    
                    // MARK: - QR Code & Search Bar
                    VStack(spacing: 16) {
                        // QR Code Utama
                        VStack(spacing: 8) {
                            Text("Scan QR untuk Presensi")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Image(uiImage: generateQRCode(from: schedule.id.uuidString))
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 140, height: 140)
                                .padding(8)
                                .background(Color.white)
                                .cornerRadius(12)
                                .shadow(color: Color.black.opacity(0.05), radius: 5, y: 3)
                        }
                        .padding(.top, 16)
                        
                        // Search Bar
                        HStack {
                            Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                            TextField("Cari anggota...", text: $searchText)
                                .font(.system(size: 15))
                        }
                        .padding(10)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(10)
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 10)
                    
                    // MARK: - List Informasi & Anggota
                    List {
                        Section(header: Text("Informasi Jadwal")) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(schedule.title).font(.headline)
                                Text(schedule.date, style: .date).font(.subheadline)
                                Text("\(schedule.date, style: .time) - \(schedule.endDate, style: .time)").font(.subheadline).foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                        
                        Section(header: Text("Daftar Anggota")) {
                            let assignedDivs = schedule.assignedTo.filter { $0 != "General" && $0 != "Core" }
                            let membersToAbsen = viewModel.getEventMembers().filter { m in
                                if assignedDivs.isEmpty || schedule.assignedTo.contains("General") { return true }
                                return assignedDivs.contains(m.division)
                            }
                            
                            let filteredMembers = membersToAbsen.filter { m in
                                if searchText.isEmpty { return true }
                                if let user = viewModel.getUser(byId: m.userId) {
                                    return user.name.localizedCaseInsensitiveContains(searchText)
                                }
                                return false
                            }
                            
                            if filteredMembers.isEmpty {
                                Text("Tidak ada anggota yang ditemukan.").foregroundColor(.secondary)
                            } else {
                                ForEach(filteredMembers) { member in
                                    if let user = viewModel.getUser(byId: member.userId) {
                                        let isAttended = schedule.attendedMemberIds.contains(user.id)
                                        
                                        HStack {
                                            VStack(alignment: .leading) {
                                                Text(user.name).font(.system(size: 15, weight: .medium))
                                                Text(member.division).font(.caption).foregroundColor(.secondary)
                                            }
                                            Spacer()
                                            
                                            VStack(alignment: .trailing, spacing: 4) {
                                                Text(isAttended ? "Hadir" : (schedule.absentMemberIds.contains(user.id) ? "Tidak Hadir" : "Not Yet Checked"))
                                                    .font(.system(size: 12, weight: .bold))
                                                    .foregroundColor(isAttended ? .green : (schedule.absentMemberIds.contains(user.id) ? .red : .gray))
                                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                                    .background(isAttended ? Color.green.opacity(0.1) : (schedule.absentMemberIds.contains(user.id) ? Color.red.opacity(0.1) : Color.gray.opacity(0.1)))
                                                    .clipShape(Capsule())
                                                
                                                // Menampilkan Jam dan Tanggal jika Hadir
                                                if isAttended, let time = attendanceTimes[user.id] {
                                                    Text(time.formatted(date: .numeric, time: .shortened))
                                                        .font(.system(size: 10))
                                                        .foregroundColor(.secondary)
                                                }
                                            }
                                        }
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            selectedUser = user.id
                                            showingAlert = true
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    // MARK: - Close Presence Button
                    if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                        Button(action: { savePresence(scheduleIndex: index) }) {
                            HStack {
                                Image(systemName: "lock.fill")
                                Text("Close Presence")
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(14)
                            .shadow(color: Color.red.opacity(0.3), radius: 5, y: 3)
                        }
                        .padding(16)
                    }
                }
                .alert("Konfirmasi", isPresented: $showingAlert) {
                    Button("Hadir") {
                        if let sUser = selectedUser {
                            if !viewModel.schedules[index].attendedMemberIds.contains(sUser) {
                                viewModel.schedules[index].attendedMemberIds.append(sUser)
                                // Catat waktu kedatangan
                                attendanceTimes[sUser] = Date()
                            }
                            viewModel.schedules[index].absentMemberIds.removeAll(where: { $0 == sUser })
                        }
                    }
                    Button("Tidak Hadir", role: .destructive) {
                        if let sUser = selectedUser {
                            viewModel.schedules[index].attendedMemberIds.removeAll(where: { $0 == sUser })
                            attendanceTimes.removeValue(forKey: sUser) // Hapus waktu jika ada
                            
                            if !viewModel.schedules[index].absentMemberIds.contains(sUser) {
                                viewModel.schedules[index].absentMemberIds.append(sUser)
                            }
                        }
                    }
                    Button("Cancel", role: .cancel) { }
                } message: {
                    Text("Pilih status kehadiran anggota.")
                }
            } else {
                Text("Schedule not found.")
            }
        }
        .navigationTitle("Attendance Check")
    }
    
    // Fungsi untuk generate QR Code
    private func generateQRCode(from string: String) -> UIImage {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        
        if let outputImage = filter.outputImage {
            if let cgimg = context.createCGImage(outputImage, from: outputImage.extent) {
                return UIImage(cgImage: cgimg)
            }
        }
        return UIImage(systemName: "xmark.circle") ?? UIImage()
    }
    
    private func savePresence(scheduleIndex: Int) {
        guard let eventId = viewModel.activeEvent?.id else { return }
        
        let schedule = viewModel.schedules[scheduleIndex]
        let assignedDivs = schedule.assignedTo.filter { $0 != "General" && $0 != "Core" }
        let membersToAbsen = viewModel.getEventMembers().filter { m in
            if assignedDivs.isEmpty || schedule.assignedTo.contains("General") { return true }
            return assignedDivs.contains(m.division)
        }.map { $0.userId }
        
        let newRecord = AttendanceRecord(
            eventId: eventId,
            scheduleId: schedule.id,
            name: schedule.title,
            date: schedule.date,
            attendedMemberIds: schedule.attendedMemberIds,
            targetMemberIds: membersToAbsen,
            attendanceTimes: attendanceTimes // Simpan data waktu kehadiran
        )
        
        viewModel.attendanceHistories.append(newRecord)
        viewModel.schedules[scheduleIndex].isAttendanceSaved = true
        presentationMode.wrappedValue.dismiss()
    }
}
