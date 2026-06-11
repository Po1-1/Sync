import SwiftUI
import CoreImage.CIFilterBuiltins

struct ManualAttendanceCheckView: View {
    @EnvironmentObject var viewModel: AppViewModel
    let name: String
    let date: Date
    let onSave: () -> Void
    
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingAlert = false
    @State private var selectedUser: UUID?
    @State private var attendedMemberIds: [UUID] = []
    
    // State baru untuk UI tracking waktu dan pencarian
    @State private var attendanceTimes: [UUID: Date] = [:]
    @State private var searchText = ""

    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                // MARK: - QR Code & Search Bar
                VStack(spacing: 16) {
                    VStack(spacing: 8) {
                        Text("Scan QR untuk Presensi")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.primary)
                        
                        // QR Code berdasarkan nama manual
                        Image(uiImage: generateQRCode(from: "MANUAL_\(name)"))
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
                
                List {
                    Section(header: Text("Daftar Anggota")) {
                        let members = viewModel.getEventMembers()
                        
                        let filteredMembers = members.filter { m in
                            if searchText.isEmpty { return true }
                            if let user = viewModel.getUser(byId: m.userId) {
                                return user.name.localizedCaseInsensitiveContains(searchText)
                            }
                            return false
                        }
                        
                        if filteredMembers.isEmpty {
                            Text("Tidak ada anggota ditemukan.").foregroundColor(.secondary)
                        } else {
                            ForEach(filteredMembers) { member in
                                if let user = viewModel.getUser(byId: member.userId) {
                                    let isAttended = attendedMemberIds.contains(user.id)
                                    
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(user.name).font(.system(size: 15, weight: .medium))
                                            Text(member.division).font(.caption).foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Image(systemName: isAttended ? "checkmark.circle.fill" : "circle")
                                                .foregroundColor(isAttended ? .green : .gray)
                                                .font(.title3)
                                            
                                            // Tampilkan Jam/Tanggal Jika Hadir
                                            if isAttended, let time = attendanceTimes[user.id] {
                                                Text(time.formatted(date: .numeric, time: .shortened))
                                                    .font(.system(size: 10))
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        if !isAttended {
                                            selectedUser = user.id
                                            showingAlert = true
                                        } else {
                                            // Batalkan kehadiran
                                            attendedMemberIds.removeAll { $0 == user.id }
                                            attendanceTimes.removeValue(forKey: user.id)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                // MARK: - Close Presence Button
                Button(action: { saveManualPresence() }) {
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
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("Konfirmasi"),
                    message: Text("Apakah Anda yakin anggota ini hadir?"),
                    primaryButton: .default(Text("Hadir")) {
                        if let sUser = selectedUser {
                            attendedMemberIds.append(sUser)
                            attendanceTimes[sUser] = Date() // Simpan waktu kehadiran
                        }
                    },
                    secondaryButton: .cancel()
                )
            }
        }
        .navigationTitle(name)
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
    
    private func saveManualPresence() {
        guard let eventId = viewModel.activeEvent?.id else { return }
        let targetMembers = viewModel.getEventMembers().map { $0.userId }
        
        let newRecord = AttendanceRecord(
            eventId: eventId,
            scheduleId: nil,
            name: name,
            date: date,
            attendedMemberIds: attendedMemberIds,
            targetMemberIds: targetMembers,
            attendanceTimes: attendanceTimes // Simpan data waktu kehadiran manual
        )
        
        viewModel.attendanceHistories.append(newRecord)
        onSave() // Close the creation modal
    }
}
