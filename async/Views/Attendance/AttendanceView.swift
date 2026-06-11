//
//  AttendanceView.swift
//  async
//

import SwiftUI

private enum DSAttendance {
    static let indigo      = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let purple      = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let danger      = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let indigoMuted = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let bgPrimary   = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1)
        : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1)
    })
    static let bgSurface   = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1)
        : UIColor.white
    })
    static let textPrimary   = Color(UIColor.label)
    static let textSecondary = Color(UIColor.secondaryLabel)
    static let textTertiary  = Color(UIColor.tertiaryLabel)
    static let border        = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 1, green: 1, blue: 1, alpha: 0.07)
        : UIColor(red: 0, green: 0, blue: 0, alpha: 0.07)
    })
    static let brandGradient = LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)
}

struct AttendanceView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var searchText = ""
    @State private var showCreateManual = false
    @State private var manualName = ""
    @State private var manualDate = Date()

    var body: some View {
        ZStack {
            DSAttendance.bgPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    
                    // MARK: Active Automatic Attendance
                    let requiredSchedules = viewModel.schedules.filter {
                        $0.eventId == viewModel.activeEvent?.id &&
                        $0.isPresenceRequired &&
                        !$0.isAttendanceSaved
                    }
                    
                    if !requiredSchedules.isEmpty {
                        VStack(spacing: 12) {
                            DSAttSectionHeader(title: "Active Automatic Attendance")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                            
                            ForEach(requiredSchedules) { schedule in
                                NavigationLink(destination: AttendanceCheckView(scheduleId: schedule.id)) {
                                    DSAttCard {
                                        HStack(spacing: 14) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .fill(DSAttendance.indigoMuted)
                                                    .frame(width: 44, height: 44)
                                                Image(systemName: "calendar.badge.clock")
                                                    .font(.system(size: 18, weight: .semibold))
                                                    .foregroundColor(DSAttendance.indigo)
                                            }
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(schedule.title)
                                                    .font(.system(size: 15, weight: .bold))
                                                    .foregroundColor(DSAttendance.textPrimary)
                                                
                                                // FITUR TANGGAL DITAMBAHKAN DI SINI
                                                HStack(spacing: 4) {
                                                    Image(systemName: "clock")
                                                    Text("\(schedule.date, style: .date) • \(schedule.date, style: .time) - \(schedule.endDate, style: .time)")
                                                }
                                                .font(.system(size: 12))
                                                .foregroundColor(DSAttendance.textSecondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundColor(DSAttendance.textTertiary)
                                        }
                                        .padding(14)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                    
                    // MARK: Create Manual Presence Button
                    if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                        Button(action: { showCreateManual = true }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Create Manual Presence")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(DSAttendance.brandGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: DSAttendance.indigo.opacity(0.3), radius: 6, y: 3)
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    // MARK: Members List
                    VStack(spacing: 12) {
                        DSAttSectionHeader(title: "Members")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                        
                        // Search Bar UI
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass").foregroundColor(DSAttendance.textTertiary)
                            TextField("Cari anggota...", text: $searchText)
                                .font(.system(size: 15))
                        }
                        .padding(.horizontal, 14).padding(.vertical, 12)
                        .background(DSAttendance.bgSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(DSAttendance.border, lineWidth: 1))
                        .padding(.horizontal, 16)
                        
                        let members = viewModel.getEventMembers().filter { m in
                            if searchText.isEmpty { return true }
                            if let user = viewModel.getUser(byId: m.userId) {
                                return user.name.localizedCaseInsensitiveContains(searchText)
                            }
                            return false
                        }
                        
                        if members.isEmpty {
                            Text("Anggota tidak ditemukan.")
                                .font(.system(size: 14))
                                .foregroundColor(DSAttendance.textSecondary)
                                .padding(.top, 10)
                        } else {
                            VStack(spacing: 8) {
                                ForEach(members) { member in
                                    if let user = viewModel.getUser(byId: member.userId) {
                                        DSAttCard {
                                            HStack(spacing: 14) {
                                                ZStack {
                                                    Circle()
                                                        .fill(DSAttendance.indigoMuted)
                                                        .frame(width: 40, height: 40)
                                                    Text(String(user.name.prefix(1)).uppercased())
                                                        .font(.system(size: 15, weight: .bold))
                                                        .foregroundStyle(DSAttendance.brandGradient)
                                                }
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(user.name)
                                                        .font(.system(size: 15, weight: .semibold))
                                                        .foregroundColor(DSAttendance.textPrimary)
                                                    Text(member.division)
                                                        .font(.system(size: 12))
                                                        .foregroundColor(DSAttendance.textSecondary)
                                                }
                                                Spacer()
                                            }
                                            .padding(12)
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Attendance")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink(destination: PresenceHistoryView()) {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundColor(DSAttendance.indigo)
                }
            }
        }
        .sheet(isPresented: $showCreateManual) {
            NavigationView {
                Form {
                    Section(header: Text("Detail Kehadiran")) {
                        TextField("Presence Name", text: $manualName)
                        DatePicker("Date & Start Time", selection: $manualDate)
                    }
                }
                .navigationTitle("New Manual Presence")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") { showCreateManual = false }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        NavigationLink(destination: ManualAttendanceCheckView(
                                name: manualName, date: manualDate,
                                onSave: { showCreateManual = false }
                            )
                        ) {
                            Text("Next").bold()
                        }
                        .disabled(manualName.isEmpty)
                    }
                }
            }
        }
    }
}

// Komponen Pembantu UI
struct DSAttCard<Content: View>: View {
    var content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .background(DSAttendance.bgSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(DSAttendance.border, lineWidth: 1))
            .shadow(color: DSAttendance.indigo.opacity(0.04), radius: 8, x: 0, y: 2)
    }
}

struct DSAttSectionHeader: View {
    let title: String
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2).fill(DSAttendance.brandGradient).frame(width: 3, height: 16)
            Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(DSAttendance.textSecondary).textCase(.uppercase).tracking(0.6)
        }
    }
}
