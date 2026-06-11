//
//  DashboardView.swift
//  async
//

import SwiftUI

private enum DS {
    static let indigo       = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight  = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoDark   = Color(red: 0.20, green: 0.24, blue: 0.70)
    static let indigoMuted  = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let indigoSubtle = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.07)
    static let purple       = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let purpleLight  = Color(red: 0.72, green: 0.47, blue: 0.97)
    static let purpleMuted  = Color(red: 0.58, green: 0.28, blue: 0.90).opacity(0.12)
    static let success      = Color(red: 0.13, green: 0.73, blue: 0.53)
    static let successMuted = Color(red: 0.13, green: 0.73, blue: 0.53).opacity(0.12)
    static let warning      = Color(red: 0.97, green: 0.56, blue: 0.18)
    static let warningMuted = Color(red: 0.97, green: 0.56, blue: 0.18).opacity(0.12)
    static let danger       = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let heroGradient = LinearGradient(colors: [Color(red: 0.22, green: 0.10, blue: 0.62), Color(red: 0.35, green: 0.18, blue: 0.82), Color(red: 0.29, green: 0.34, blue: 0.90)], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let heroBg = Color(red: 0.88, green: 0.87, blue: 0.97)
    static let bgPrimary  = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1) : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1) })
    static let bgSurface  = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1) : UIColor.white })
    static let bgElevated = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 0.17, green: 0.17, blue: 0.24, alpha: 1) : UIColor(red: 0.95, green: 0.95, blue: 0.99, alpha: 1) })
    static let textPrimary   = Color(UIColor.label)
    static let textSecondary = Color(UIColor.secondaryLabel)
    static let textTertiary  = Color(UIColor.tertiaryLabel)
    static let border        = Color(UIColor { t in t.userInterfaceStyle == .dark ? UIColor(red: 1, green: 1, blue: 1, alpha: 0.07) : UIColor(red: 0, green: 0, blue: 0, alpha: 0.07) })
    static let brandGradient = LinearGradient(colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let divisionPalette: [Color] = [ Color(red: 0.29, green: 0.34, blue: 0.90), Color(red: 0.58, green: 0.28, blue: 0.90), Color(red: 0.13, green: 0.73, blue: 0.53), Color(red: 0.97, green: 0.56, blue: 0.18), Color(red: 0.94, green: 0.27, blue: 0.27), Color(red: 0.07, green: 0.68, blue: 0.86), Color(red: 0.95, green: 0.28, blue: 0.65), Color(red: 0.30, green: 0.72, blue: 0.27), Color(red: 0.55, green: 0.42, blue: 0.24), Color(red: 0.20, green: 0.55, blue: 0.90) ]
}

struct DivisionProgress: Identifiable {
    let id: UUID
    let name: String
    let color: Color
    let completedTasks: Int
    let totalTasks: Int
    var fraction: Double { totalTasks == 0 ? 0 : Double(completedTasks) / Double(totalTasks) }
    var percentage: Int { Int(fraction * 100) }
}

private struct DivisionBarRow: View {
    let division: DivisionProgress
    @State private var animate = false
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Circle().fill(division.color).frame(width: 8, height: 8)
                Text(division.name).font(.system(size: 13, weight: .semibold)).foregroundColor(DS.textPrimary).lineLimit(1)
                Spacer()
                Text("\(division.completedTasks)/\(division.totalTasks) tasks").font(.system(size: 11, weight: .medium)).foregroundColor(DS.textTertiary)
                Text("\(division.percentage)%").font(.system(size: 13, weight: .bold)).foregroundColor(division.color).frame(width: 36, alignment: .trailing)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous).fill(division.color.opacity(0.12)).frame(height: 7)
                    RoundedRectangle(cornerRadius: 4, style: .continuous).fill(division.color)
                        .frame(width: animate ? max(7, geo.size.width * CGFloat(division.fraction)) : 0, height: 7)
                        .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.1), value: animate)
                }
            }.frame(height: 7)
        }.onAppear { animate = true }
    }
}

enum SecurityAction { case deleteEvent, endEvent, leaveEvent }

struct DashboardView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showingEditEvent     = false
    @State private var copiedToClipboard    = false
    
    // Fitur Notifikasi & Reminders
    @State private var showReminderPopup    = false
    @State private var activeReminders: [String] = []
    @State private var hasSeenReminders     = true // Default true
    
    // Fitur Security Modal
    @State private var showSecurityPopup    = false
    @State private var securityAction: SecurityAction = .leaveEvent
    @State private var securityPassword     = ""
    @State private var securityErrorMessage: String? = nil
    @State private var animateBlob          = false
    
    // Fitur Search Overlay
    @State private var searchText           = ""
    @State private var showSearchOverlay    = false
    @State private var searchHistory: [String] = []
    
    // Key spesifik untuk menyimpan history berdasarkan Event ID
    private var searchHistoryKey: String {
        return "recentSearches_\(viewModel.activeEvent?.id.uuidString ?? "global")"
    }
    
    // Fitur Filter Tasks Dashboard
    @State private var taskFilter           = "All Tasks"
    // State untuk Modals Click Task Dashboard / Search
    @State private var taskToEdit: TaskItem?
    @State private var taskToSubmit: TaskItem?
    
    @State private var showProAlert         = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 0) {
                    DS.heroBg.frame(height: 340)
                    DS.bgPrimary
                }.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        if let event = viewModel.activeEvent {
                            heroCard(event: event)
                                .padding(.horizontal, 16).padding(.top, 8)
                            VStack(spacing: 20) {
                                progressSection()
                                
                                if event.isEnded { endedSection(event: event) }
                                else            { activeSection(event: event) }
                            }
                            .padding(.horizontal, 16).padding(.top, 20).padding(.bottom, 40)
                            .background(
                                DS.bgPrimary.clipShape(
                                    UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28)
                                )
                            )
                            .padding(.top, 12)
                        }
                    }
                }
                .navigationTitle("Dashboard")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbarContent() }
                .sheet(isPresented: $showingEditEvent) {
                    if let event = viewModel.activeEvent { EditEventView(event: event) }
                }
                // Sheet dari klik Dashboard Tasks / Click dari hasil Search Task
                .sheet(item: $taskToEdit) { task in EditTaskView(task: task) }
                .sheet(item: $taskToSubmit) { task in SubmitTaskView(task: task) }
                
                .alert("Upgrade to use these features", isPresented: $showProAlert) {
                    Button("Cancel", role: .cancel) { }
                    Button("Try PRO Plan") { showingEditEvent = true }
                } message: {
                    Text("Fitur Absensi, Auto-Reminder, Riwayat Revisi, dan Progress Real-time khusus untuk pengguna PRO. Upgrade sekarang.")
                }
                
                if showReminderPopup && !showSecurityPopup { reminderOverlay() }
                if showSecurityPopup { securityOverlay() }
                if showSearchOverlay { searchOverlay() }
            }
        }
        .onAppear {
            checkRemindersStatus()
            loadSearchHistory()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { animateBlob = true }
        }
        .onChange(of: viewModel.activeEvent?.id) { _, _ in
            checkRemindersStatus()
            loadSearchHistory()
        }
    }

    // MARK: - Hero Card
    @ViewBuilder
    private func heroCard(event: Event) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous).fill(DS.heroGradient)
            Group {
                Circle().fill(Color(red: 0.55, green: 0.25, blue: 0.95).opacity(0.55)).frame(width: 180, height: 180).blur(radius: 40).offset(x: animateBlob ? 60 : 40, y: animateBlob ? -20 : -5).animation(.easeInOut(duration: 5).repeatForever(autoreverses: true), value: animateBlob)
                Circle().fill(Color(red: 0.20, green: 0.10, blue: 0.70).opacity(0.60)).frame(width: 160, height: 160).blur(radius: 36).offset(x: animateBlob ? -50 : -35, y: animateBlob ? 30 : 15).animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: animateBlob)
                Circle().fill(DS.purpleLight.opacity(0.30)).frame(width: 100, height: 100).blur(radius: 24).offset(x: animateBlob ? 25 : 40, y: animateBlob ? 35 : 20).animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animateBlob)
            }.clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            GeometryReader { _ in
                Canvas { ctx, size in
                    for row in stride(from: 0, through: size.height, by: 18) {
                        for col in stride(from: 0, through: size.width, by: 18) {
                            ctx.fill(Path(ellipseIn: CGRect(x: col, y: row, width: 2, height: 2)), with: .color(.white.opacity(0.05)))
                        }
                    }
                }
            }
            VStack(spacing: 0) {
                // HEADER
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Active Committee").font(.system(size: 11, weight: .semibold)).foregroundColor(.white.opacity(0.65)).textCase(.uppercase).tracking(0.8).padding(.leading, 2)
                        HStack(alignment: .center, spacing: 8) {
                            Text(event.name).font(.system(size: 20, weight: .bold, design: .rounded)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.75).padding(.leading, 2)
                            if event.isProfessional {
                                Image(systemName: "crown.fill").font(.system(size: 12)).foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                                Text("PRO").font(.system(size: 10, weight: .bold)).foregroundColor(.white).padding(.horizontal, 8).padding(.vertical, 3).background(DS.purple).clipShape(Capsule())
                            }
                        }
                        Text(viewModel.getRoleLabel()).font(.system(size: 10, weight: .bold)).foregroundColor(.white.opacity(0.90)).padding(.horizontal, 10).padding(.vertical, 4).background(Color.white.opacity(0.16)).clipShape(Capsule())
                    }
                    Spacer()
                    if !event.isEnded && viewModel.currentUserRole == .owner {
                        Button(action: { showingEditEvent = true }) {
                            Image(systemName: "pencil").font(.system(size: 14, weight: .bold)).foregroundColor(.white).frame(width: 32, height: 32).background(Color.white.opacity(0.18)).clipShape(Circle())
                        }
                    }
                }
                .padding(.horizontal, 20).padding(.top, 22)
                
                HStack(spacing: 8) {
                    if !event.isEnded && (viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator) {
                        Button(action: {
                            UIPasteboard.general.string = event.joinCode
                            withAnimation(.spring(response: 0.3)) { copiedToClipboard = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { withAnimation { copiedToClipboard = false } }
                        }) {
                            HStack(spacing: 5) {
                                Image(systemName: copiedToClipboard ? "checkmark.circle.fill" : "doc.on.doc.fill").font(.system(size: 11, weight: .bold)).foregroundColor(copiedToClipboard ? DS.success : .white).scaleEffect(copiedToClipboard ? 1.15 : 1.0)
                                Text(copiedToClipboard ? "Copied!" : event.joinCode).font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundColor(.white)
                            }
                            .padding(.horizontal, 12).padding(.vertical, 7).background(Color.white.opacity(0.18)).clipShape(Capsule()).overlay(Capsule().stroke(Color.white.opacity(0.30), lineWidth: 1))
                        }
                        .animation(.spring(response: 0.3), value: copiedToClipboard)
                    }
                    if event.isEnded {
                        Text("Ended").font(.system(size: 10, weight: .bold)).foregroundColor(DS.success).padding(.horizontal, 10).padding(.vertical, 4).background(DS.success.opacity(0.20)).clipShape(Capsule())
                    }
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.top, 10)
                
                Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1).padding(.horizontal, 20).padding(.top, 16)
                
                // QUICK ACTIONS
                if !event.isEnded {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            quickActionButton(icon: "person.3.fill", label: "Members", destination: AnyView(ManageMembersView()))
                                .frame(width: 80, height: 80)
                                
                            if event.isProfessional {
                                quickActionButton(icon: "qrcode.viewfinder", label: "Absensi", destination: AnyView(AttendanceView()))
                                    .frame(width: 80, height: 80)
                            } else {
                                Button(action: { showProAlert = true }) {
                                    VStack(spacing: 8) {
                                        ZStack {
                                            Circle().fill(Color.white.opacity(0.18)).frame(width: 48, height: 48)
                                            Image(systemName: "qrcode.viewfinder").font(.system(size: 20, weight: .semibold)).foregroundColor(.white)
                                            Image(systemName: "lock.fill").font(.system(size: 12)).foregroundColor(DS.warning).offset(x: 14, y: -14)
                                        }
                                        Text("Absensi").font(.system(size: 11, weight: .semibold)).foregroundColor(.white.opacity(0.85)).lineLimit(1)
                                    }.frame(width: 60)
                                }
                                .buttonStyle(PlainButtonStyle()).frame(width: 80, height: 80)
                            }
                            
                            quickActionButton(icon: "doc.text.magnifyingglass", label: "SOP", destination: AnyView(SOPListView()))
                                .frame(width: 80, height: 80)
                            
                            if viewModel.currentUserRole == .owner {
                                quickActionButton(icon: "rectangle.stack.badge.person.crop", label: "Divisions", destination: AnyView(ManageDivisionView()))
                                    .frame(width: 80, height: 80)
                            }
                            if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                                quickActionButton(icon: "doc.text.fill", label: "Rekap", destination: AnyView(MonthlyRecapView()))
                                    .frame(width: 80, height: 80)
                            }
                        }
                        .padding(.horizontal, 20).padding(.vertical, 10)
                    }
                    .padding(.bottom, 20)
                } else {
                    Spacer().frame(height: 20)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color(red: 0.22, green: 0.10, blue: 0.62).opacity(0.40), radius: 24, x: 0, y: 12).shadow(color: Color.black.opacity(0.10), radius: 6, x: 0, y: 3)
    }
    
    private func quickActionButton(icon: String, label: String, destination: AnyView) -> some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(Color.white.opacity(0.18)).frame(width: 48, height: 48)
                    Image(systemName: icon).font(.system(size: 20, weight: .semibold)).foregroundColor(.white)
                }
                Text(label).font(.system(size: 11, weight: .semibold)).foregroundColor(.white.opacity(0.85)).lineLimit(1)
            }.frame(width: 60)
        }.buttonStyle(PlainButtonStyle())
    }

    @ViewBuilder
    private func activeAttendanceHeroCard() -> some View {
        let now = Date()
        let activeSchedules = viewModel.schedules.filter {
            $0.eventId == viewModel.activeEvent?.id &&
            $0.isPresenceRequired &&
            now >= $0.date && now <= $0.endDate
        }
        
        if let current = activeSchedules.first {
            DSCard {
                VStack(spacing: 0) {
                    HStack {
                        DSSectionHeader(title: "Active Attendance")
                        Spacer()
                        DSBadge(label: "LIVE", color: DS.success)
                    }
                    .padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 12)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(current.title).font(.system(size: 18, weight: .bold)).foregroundColor(DS.textPrimary)
                        HStack {
                            Image(systemName: "clock")
                            Text("\(current.date, style: .time) - \(current.endDate, style: .time)")
                        }.font(.system(size: 13)).foregroundColor(DS.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 18)
                    
                    NavigationLink(destination: AttendanceView()) {
                        HStack {
                            Text(viewModel.currentUserRole == .member ? "Lihat Status Absen" : "Mulai Absen").font(.headline)
                            Image(systemName: "arrow.right")
                        }
                        .frame(maxWidth: .infinity).padding().background(DS.brandGradient).foregroundColor(.white).clipShape(Capsule()).padding(18)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func progressSection() -> some View {
        let isPro = viewModel.activeEvent?.isProfessional ?? false
        
        VStack(spacing: 20) {
            if isPro { activeAttendanceHeroCard() }
            
            ZStack {
                DSCard {
                    VStack(spacing: 0) {
                        HStack {
                            DSSectionHeader(title: "Committee Progress")
                            Spacer()
                            DSBadge(label: "PRO", color: DS.purple)
                        }.padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 16)
                        ZStack {
                            Circle().stroke(DS.bgElevated, lineWidth: 14)
                            Circle().trim(from: 0, to: CGFloat(viewModel.getEventProgress()))
                                .stroke(DS.brandGradient, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .animation(.spring(response: 0.8, dampingFraction: 0.75), value: viewModel.getEventProgress())
                            Circle().fill(RadialGradient(colors: [DS.indigoDark.opacity(0.18), .clear], center: .center, startRadius: 30, endRadius: 60))
                            VStack(spacing: 2) {
                                Text(String(format: "%.0f%%", viewModel.getEventProgress() * 100))
                                    .font(.system(size: 28, weight: .bold, design: .rounded)).foregroundStyle(DS.brandGradient)
                                Text("completed").font(.system(size: 11, weight: .medium)).foregroundColor(DS.textTertiary)
                            }
                        }.frame(width: 140, height: 140)
                        
                        let divisions = buildDivisionProgress()
                        if !divisions.isEmpty {
                            VStack(spacing: 0) {
                                HStack(spacing: 8) {
                                    Rectangle().fill(DS.border).frame(height: 1)
                                    Text("By Division").font(.system(size: 10, weight: .bold)).foregroundColor(DS.textTertiary).textCase(.uppercase).tracking(0.7).fixedSize()
                                    Rectangle().fill(DS.border).frame(height: 1)
                                }.padding(.horizontal, 18).padding(.top, 20).padding(.bottom, 16)
                                VStack(spacing: 12) {
                                    ForEach(divisions) { division in
                                        DivisionBarRow(division: division).padding(.horizontal, 18)
                                    }
                                }.padding(.bottom, 18)
                            }
                        } else {
                            HStack(spacing: 8) {
                                Image(systemName: "rectangle.stack").font(.system(size: 14)).foregroundColor(DS.textTertiary)
                                Text("No divisions with tasks yet.").font(.system(size: 13)).foregroundColor(DS.textTertiary)
                            }.padding(.top, 16).padding(.bottom, 20)
                        }
                    }
                }
                .blur(radius: isPro ? 0 : 8)
                .allowsHitTesting(isPro)
                
                if !isPro {
                    VStack(spacing: 12) {
                        Image(systemName: "lock.fill").font(.system(size: 32)).foregroundColor(DS.purple)
                        Text("Tingkatkan ke PRO Plan").font(.system(size: 16, weight: .bold)).foregroundColor(DS.textPrimary)
                        Text("Pantau performa panitia secara langsung.").font(.system(size: 12)).foregroundColor(DS.textSecondary)
                        
                        Button(action: { showingEditEvent = true }) {
                            Text("Try PRO Plan")
                                .font(.system(size: 14, weight: .bold)).foregroundColor(.white).padding(.horizontal, 24).padding(.vertical, 12).background(DS.brandGradient).clipShape(Capsule()).shadow(color: DS.purple.opacity(0.3), radius: 5, y: 3)
                        }
                        .padding(.top, 8)
                    }
                    .padding(24).background(DS.bgSurface.opacity(0.85)).clipShape(RoundedRectangle(cornerRadius: 16)).shadow(radius: 10)
                }
            }
        }
    }

    private func buildDivisionProgress() -> [DivisionProgress] {
        guard let eventId = viewModel.activeEvent?.id else { return [] }
        let eventDivisions = viewModel.getActiveEventDivisions()
        var results: [DivisionProgress] = []
        let allTasks = viewModel.getEventTasks()
        let eventMembers = viewModel.members.filter { $0.eventId == eventId }
        
        for (index, division) in eventDivisions.enumerated() {
            let membersInDiv = eventMembers.filter { $0.division == division.name }
            let memberNames = membersInDiv.compactMap { viewModel.getUser(byId: $0.userId)?.name }
            
            let divTasks = allTasks.filter { memberNames.contains($0.assignedTo) }
            
            guard !divTasks.isEmpty else { continue }
            let done  = divTasks.filter { $0.status == .done }.count
            let color = DS.divisionPalette[index % DS.divisionPalette.count]
            results.append(DivisionProgress(id: division.id, name: division.name, color: color, completedTasks: done, totalTasks: divTasks.count))
        }
        return results.sorted { $0.fraction < $1.fraction }
    }

    // MARK: - Ended Section
    @ViewBuilder
    private func endedSection(event: Event) -> some View {
        VStack(spacing: 16) {
            DSCard {
                HStack(spacing: 12) {
                    ZStack { Circle().fill(DS.successMuted).frame(width: 40, height: 40); Image(systemName: "checkmark.seal.fill").font(.system(size: 18)).foregroundColor(DS.success) }
                    VStack(alignment: .leading, spacing: 2) { Text("Committee Ended").font(.system(size: 15, weight: .bold)).foregroundColor(DS.success); Text("All data is now read-only").font(.system(size: 12)).foregroundColor(DS.textSecondary) }
                    Spacer()
                }.padding(16)
            }
            let hasEvaluated = viewModel.evaluations.contains { $0.eventId == event.id && $0.userId == viewModel.currentUser?.id }
            if !hasEvaluated {
                NavigationLink(destination: EvaluationView()) {
                    HStack(spacing: 10) {
                        ZStack { Circle().fill(Color.white.opacity(0.2)).frame(width: 36, height: 36); Image(systemName: "star.bubble.fill").font(.system(size: 16, weight: .semibold)).foregroundColor(.white) }
                        VStack(alignment: .leading, spacing: 1) { Text("Fill Out Evaluation").font(.system(size: 15, weight: .bold)).foregroundColor(.white); Text("Share your experience").font(.system(size: 12)).foregroundColor(.white.opacity(0.75)) }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).foregroundColor(.white.opacity(0.7))
                    }
                    .padding(16).background(LinearGradient(colors: [DS.warning, Color(red: 0.97, green: 0.42, blue: 0.15)], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous)).shadow(color: DS.warning.opacity(0.30), radius: 8, y: 4)
                }
            } else {
                DSCard {
                    HStack(spacing: 12) {
                        ZStack { Circle().fill(DS.bgElevated).frame(width: 40, height: 40); Image(systemName: "checkmark.seal.fill").font(.system(size: 18)).foregroundColor(DS.textTertiary) }
                        Text("Evaluation Submitted").font(.system(size: 15, weight: .semibold)).foregroundColor(DS.textSecondary)
                        Spacer()
                    }.padding(16)
                }
            }
            if viewModel.currentUserRole == .owner {
                NavigationLink(destination: EvaluationSummaryView()) {
                    HStack(spacing: 10) {
                        ZStack { Circle().fill(Color.white.opacity(0.2)).frame(width: 36, height: 36); Image(systemName: "chart.bar.doc.horizontal").font(.system(size: 16, weight: .semibold)).foregroundColor(.white) }
                        VStack(alignment: .leading, spacing: 1) { Text("View Evaluation Report").font(.system(size: 15, weight: .bold)).foregroundColor(.white); Text("Team evaluation summary").font(.system(size: 12)).foregroundColor(.white.opacity(0.75)) }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).foregroundColor(.white.opacity(0.7))
                    }
                    .padding(16).background(DS.brandGradient).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous)).shadow(color: DS.indigo.opacity(0.30), radius: 8, y: 4)
                }
            }
        }
    }

    @ViewBuilder
    private func activeSection(event: Event) -> some View {
        VStack(spacing: 20) {
            upcomingTasksSection()
            upcomingSchedulesSection()
            dangerZoneSection()
        }
    }

    @ViewBuilder
    private func upcomingTasksSection() -> some View {
        VStack(spacing: 12) {
            HStack {
                DSSectionHeader(title: "Tasks")
                Spacer()
                Menu {
                    Button("All Tasks") { taskFilter = "All Tasks" }
                    Button("Overdue") { taskFilter = "Overdue" }
                    Button("Next 7 Days") { taskFilter = "Next 7 Days" }
                } label: {
                    HStack(spacing: 4) {
                        Text(taskFilter).font(.system(size: 12, weight: .semibold))
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    }
                    .foregroundColor(DS.indigo)
                }
            }
            
            let now = Date()
            let calendar = Calendar.current
            let next7 = calendar.date(byAdding: .day, value: 7, to: calendar.startOfDay(for: now))!
            
            let pendingTasks = viewModel.getEventTasks().filter { t in
                if t.status == .done { return false }
                if !searchText.isEmpty && !t.title.localizedCaseInsensitiveContains(searchText) { return false }
                
                switch taskFilter {
                case "Overdue": return t.deadline < now
                case "Next 7 Days": return t.deadline >= now && t.deadline <= next7
                default: return true
                }
            }.sorted { $0.deadline < $1.deadline }
            
            if pendingTasks.isEmpty {
                emptyStateCard(icon: "checkmark.circle.fill", message: "No urgent tasks.", color: DS.success)
            } else {
                VStack(spacing: 8) {
                    ForEach(pendingTasks.prefix(3)) { task in
                        let isLate = task.deadline < now
                        
                        Button(action: {
                            if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                                taskToEdit = task
                            } else {
                                taskToSubmit = task
                            }
                        }) {
                            DSCard {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous).fill(isLate ? DS.danger.opacity(0.12) : DS.warningMuted).frame(width: 38, height: 38)
                                        Image(systemName: "clock.fill").font(.system(size: 15, weight: .semibold)).foregroundColor(isLate ? DS.danger : DS.warning)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(task.title).font(.system(size: 14, weight: .semibold)).foregroundColor(isLate ? DS.danger : DS.textPrimary)
                                        HStack(spacing: 4) {
                                            Image(systemName: "calendar").font(.system(size: 10)).foregroundColor(isLate ? DS.danger.opacity(0.8) : DS.textTertiary)
                                            Text("Deadline: \(task.deadline, style: .date)").font(.system(size: 12)).foregroundColor(isLate ? DS.danger.opacity(0.8) : DS.textSecondary)
                                        }
                                    }
                                    Spacer()
                                    Circle().fill(isLate ? DS.danger : DS.warning).frame(width: 8, height: 8)
                                }.padding(14)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func upcomingSchedulesSection() -> some View {
        VStack(spacing: 12) {
            HStack {
                DSSectionHeader(title: "Next 7 Days")
                Spacer()
            }
            let calendar = Calendar.current
            let now      = Date()
            let today    = calendar.startOfDay(for: now)
            let next7    = calendar.date(byAdding: .day, value: 7, to: today)!
            let upcomingSchedules = viewModel.schedules.filter { s in
                s.eventId == viewModel.activeEvent?.id &&
                s.endDate > now && s.date <= next7 &&
                (s.assignedTo.contains("General") || s.assignedTo.contains(viewModel.currentUserDivision) ||
                ((viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator) && s.assignedTo.contains("Core")) ||
                s.creatorId == viewModel.currentUser?.id)
                && (searchText.isEmpty || s.title.localizedCaseInsensitiveContains(searchText))
            }.sorted { $0.date < $1.date }
            if upcomingSchedules.isEmpty {
                emptyStateCard(icon: "calendar.badge.checkmark", message: "No schedule in the next 7 days.", color: DS.indigoLight)
            } else {
                VStack(spacing: 8) {
                    ForEach(upcomingSchedules.prefix(3)) { schedule in
                        DSCard {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous).fill(DS.indigoMuted).frame(width: 38, height: 38)
                                    Image(systemName: "calendar.badge.clock").font(.system(size: 15, weight: .semibold)).foregroundColor(DS.indigo)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(schedule.title).font(.system(size: 14, weight: .semibold)).foregroundColor(DS.textPrimary)
                                    HStack(spacing: 6) {
                                        Text(schedule.date, style: .date)
                                        Text("•")
                                        Text(schedule.date, style: .time)
                                    }.font(.system(size: 12)).foregroundColor(DS.textSecondary)
                                }
                                Spacer()
                                Circle().fill(DS.indigoLight).frame(width: 8, height: 8)
                            }.padding(14)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func dangerZoneSection() -> some View {
        VStack(spacing: 12) {
            if viewModel.currentUserRole == .owner {
                dangerSeparator()
                dangerButton(
                    icon: "stop.circle.fill", iconColor: DS.warning, iconBg: DS.warningMuted,
                    title: "End Committee", subtitle: "Data becomes read-only afterwards",
                    borderColor: DS.warning
                ) { securityAction = .endEvent; showSecurityPopup = true }
                dangerButton(
                    icon: "trash.fill", iconColor: DS.danger, iconBg: DS.danger.opacity(0.12),
                    title: "Delete Committee", subtitle: "All data will be permanently removed",
                    borderColor: DS.danger
                ) { securityAction = .deleteEvent; showSecurityPopup = true }
            } else if viewModel.currentUserRole == .coordinator || viewModel.currentUserRole == .member {
                dangerSeparator()
                dangerButton(
                    icon: "rectangle.portrait.and.arrow.right.fill", iconColor: DS.danger, iconBg: DS.danger.opacity(0.12),
                    title: "Leave Committee", subtitle: "Your access to this event will be revoked",
                    borderColor: DS.danger
                ) { securityAction = .leaveEvent; showSecurityPopup = true }
            }
        }.padding(.bottom, 8)
    }

    private func dangerSeparator() -> some View {
        HStack {
            Rectangle().fill(DS.border).frame(height: 1)
            Text("Danger Zone").font(.system(size: 11, weight: .bold)).foregroundColor(DS.textTertiary).textCase(.uppercase).tracking(0.8).fixedSize()
            Rectangle().fill(DS.border).frame(height: 1)
        }.padding(.top, 8)
    }

    private func dangerButton(icon: String, iconColor: Color, iconBg: Color, title: String, subtitle: String, borderColor: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous).fill(iconBg).frame(width: 38, height: 38)
                    Image(systemName: icon).font(.system(size: 17, weight: .semibold)).foregroundColor(iconColor)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.system(size: 15, weight: .semibold)).foregroundColor(iconColor)
                    Text(subtitle).font(.system(size: 11)).foregroundColor(DS.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundColor(DS.textTertiary)
            }
            .padding(14).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(borderColor.opacity(0.25), lineWidth: 1.5))
        }
    }

    private func emptyStateCard(icon: String, message: String, color: Color) -> some View {
        DSCard {
            HStack(spacing: 12) {
                Image(systemName: icon).font(.system(size: 20)).foregroundColor(color.opacity(0.7))
                Text(message).font(.system(size: 13)).foregroundColor(DS.textSecondary)
                Spacer()
            }.padding(16)
        }
    }

    // MARK: - Search Overlay
    @ViewBuilder
    private func searchOverlay() -> some View {
        ZStack(alignment: .top) {
            DS.bgPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showSearchOverlay = false
                        }
                    }) { Image(systemName: "chevron.left").font(.system(size: 18, weight: .bold)).foregroundColor(DS.textPrimary) }
                    
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").foregroundColor(DS.textTertiary)
                        TextField("Search Tasks, Schedules...", text: $searchText)
                            .onSubmit { saveSearch(searchText) }
                            .submitLabel(.search)
                        
                        if !searchText.isEmpty {
                            Button(action: { searchText = "" }) { Image(systemName: "xmark.circle.fill").foregroundColor(DS.textTertiary) }
                        }
                    }
                    .padding(10).background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding().background(DS.bgSurface)
                
                if !searchHistory.isEmpty && searchText.isEmpty {
                    List {
                        Section(header: HStack {
                            Text("Recent Searches")
                            Spacer()
                            Button("Clear All") { clearSearchHistory() }.font(.system(size: 12, weight: .semibold)).foregroundColor(DS.danger)
                        }) {
                            ForEach(searchHistory, id: \.self) { item in
                                HStack {
                                    Image(systemName: "clock").foregroundColor(DS.textTertiary)
                                    Text(item).foregroundColor(DS.textPrimary)
                                    Spacer()
                                    Image(systemName: "arrow.up.backward").foregroundColor(DS.textTertiary).font(.system(size: 12))
                                }
                                .contentShape(Rectangle())
                                .onTapGesture { searchText = item; saveSearch(item) }
                                .contextMenu { Button(role: .destructive) { deleteSearch(item) } label: { Label("Delete History", systemImage: "trash") } }
                            }
                        }
                    }.listStyle(.plain)
                } else if !searchText.isEmpty {
                    let term = searchText.lowercased()
                    let matchingTasks = viewModel.getEventTasks().filter { $0.title.lowercased().contains(term) }
                    let matchingSchedules = viewModel.schedules.filter {
                        $0.eventId == viewModel.activeEvent?.id && $0.title.lowercased().contains(term)
                    }
                    
                    if matchingTasks.isEmpty && matchingSchedules.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass").font(.system(size: 40)).foregroundColor(DS.indigo.opacity(0.5))
                            Text("Tidak menemukan hasil untuk '\(searchText)'").font(.system(size: 14)).foregroundColor(DS.textSecondary)
                        }
                        Spacer()
                    } else {
                        List {
                            if !matchingTasks.isEmpty {
                                Section(header: Text("Tugas (Tasks)")) {
                                    ForEach(matchingTasks) { task in
                                        Button(action: {
                                            if viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator {
                                                taskToEdit = task
                                            } else {
                                                taskToSubmit = task
                                            }
                                        }) {
                                            HStack(spacing: 14) {
                                                Image(systemName: "checkmark.square.fill").foregroundColor(DS.indigo).font(.system(size: 18))
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(task.title).font(.system(size: 14, weight: .semibold)).foregroundColor(DS.textPrimary)
                                                    Text("Status: \(task.status.rawValue)").font(.system(size: 12)).foregroundColor(DS.textSecondary)
                                                }
                                                Spacer()
                                                Image(systemName: "chevron.right").font(.system(size: 12)).foregroundColor(DS.textTertiary)
                                            }
                                            .padding(.vertical, 4)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                            if !matchingSchedules.isEmpty {
                                Section(header: Text("Jadwal (Schedules)")) {
                                    ForEach(matchingSchedules) { schedule in
                                        HStack(spacing: 14) {
                                            Image(systemName: "calendar").foregroundColor(DS.purple).font(.system(size: 18))
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(schedule.title).font(.system(size: 14, weight: .semibold)).foregroundColor(DS.textPrimary)
                                                Text(schedule.date, style: .date).font(.system(size: 12)).foregroundColor(DS.textSecondary)
                                            }
                                        }.padding(.vertical, 4)
                                    }
                                }
                            }
                        }.listStyle(.plain)
                    }
                } else { Spacer() }
            }
        }
        .transition(.move(edge: .top).combined(with: .opacity)).zIndex(100)
    }

    // MARK: - Security Overlay & Search Persistence Logic
    @ViewBuilder
    private func securityOverlay() -> some View {
        Color.black.opacity(0.55).ignoresSafeArea().onTapGesture { closeSecurityPopup() }
        VStack {
            Spacer()
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    ZStack {
                        Circle().fill(securityAction == .endEvent ? DS.warningMuted : DS.danger.opacity(0.12)).frame(width: 60, height: 60)
                        Image(systemName: securityAction == .deleteEvent ? "trash.fill" : securityAction == .endEvent ? "stop.circle.fill" : "rectangle.portrait.and.arrow.right.fill")
                            .font(.system(size: 24, weight: .semibold)).foregroundColor(securityAction == .endEvent ? DS.warning : DS.danger)
                    }
                    Text(getSecurityTitle()).font(.system(size: 18, weight: .bold)).foregroundColor(securityAction == .endEvent ? DS.warning : DS.danger)
                    Text(getSecurityMessage()).font(.system(size: 13)).foregroundColor(DS.textSecondary).multilineTextAlignment(.center)
                }
                if let errorMessage = securityErrorMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.circle.fill").foregroundColor(DS.danger).font(.system(size: 13))
                        Text(errorMessage).font(.system(size: 13)).foregroundColor(DS.danger)
                    }.padding(.horizontal, 14).padding(.vertical, 10).background(DS.danger.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)).transition(.opacity.combined(with: .scale(scale: 0.97)))
                }
                HStack(spacing: 10) {
                    Image(systemName: "lock.fill").foregroundColor(DS.textTertiary).font(.system(size: 14))
                    SecureField("Your account password", text: $securityPassword).font(.system(size: 15))
                }.padding(.horizontal, 16).padding(.vertical, 14).background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(DS.border, lineWidth: 1))
                HStack(spacing: 12) {
                    Button("Cancel") { closeSecurityPopup() }.font(.system(size: 15, weight: .semibold)).foregroundColor(DS.textSecondary).frame(maxWidth: .infinity).padding(.vertical, 14).background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button("Confirm") { verifyAndExecuteSecurityAction() }.font(.system(size: 15, weight: .bold)).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(securityAction == .endEvent ? AnyShapeStyle(LinearGradient(colors: [DS.warning, Color(red: 0.97, green: 0.42, blue: 0.15)], startPoint: .leading, endPoint: .trailing)) : AnyShapeStyle(LinearGradient(colors: [DS.danger, Color(red: 0.80, green: 0.18, blue: 0.18)], startPoint: .leading, endPoint: .trailing)))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).shadow(color: (securityAction == .endEvent ? DS.warning : DS.danger).opacity(0.30), radius: 6, y: 3)
                }
            }.padding(24).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(DS.border, lineWidth: 1)).shadow(color: Color.black.opacity(0.20), radius: 30, y: 10).padding(.horizontal, 20).padding(.bottom, 24)
        }.transition(.move(edge: .bottom).combined(with: .opacity)).animation(.spring(response: 0.4, dampingFraction: 0.8), value: showSecurityPopup).ignoresSafeArea(.keyboard)
    }
    
    private func getSecurityTitle() -> String { switch securityAction { case .deleteEvent: return "Delete Committee?"; case .endEvent: return "End Committee?"; case .leaveEvent: return "Leave Committee?" } }
    private func getSecurityMessage() -> String { switch securityAction { case .deleteEvent: return "All data will be permanently deleted."; case .endEvent: return "Once ended, all data becomes read-only."; case .leaveEvent: return "You will no longer be able to access this event." } }
    private func closeSecurityPopup() { withAnimation { showSecurityPopup = false }; securityPassword = ""; securityErrorMessage = nil }
    private func verifyAndExecuteSecurityAction() {
        guard let currentUser = viewModel.currentUser else { return }
        if securityPassword == currentUser.password {
            if let eventId = viewModel.activeEvent?.id {
                switch securityAction {
                case .deleteEvent: viewModel.deleteEvent(eventId: eventId)
                case .endEvent:    viewModel.endEvent(eventId: eventId)
                case .leaveEvent:
                    viewModel.members.removeAll { $0.eventId == eventId && $0.userId == currentUser.id }
                    viewModel.activeEvent = nil
                }
            }
            closeSecurityPopup()
        } else { withAnimation { securityErrorMessage = "The password you entered is incorrect." } }
    }
    
    // MARK: - Search History Logic
    private func saveSearch(_ term: String) {
        let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines); guard !trimmed.isEmpty else { return }
        searchHistory.removeAll { $0.lowercased() == trimmed.lowercased() }
        searchHistory.insert(trimmed, at: 0)
        if searchHistory.count > 8 { searchHistory.removeLast() }
        UserDefaults.standard.set(searchHistory, forKey: searchHistoryKey)
    }
    private func loadSearchHistory() { searchHistory = UserDefaults.standard.stringArray(forKey: searchHistoryKey) ?? [] }
    private func deleteSearch(_ term: String) { searchHistory.removeAll { $0 == term }; UserDefaults.standard.set(searchHistory, forKey: searchHistoryKey) }
    private func clearSearchHistory() { searchHistory.removeAll(); UserDefaults.standard.set(searchHistory, forKey: searchHistoryKey) }

    // MARK: - Reminder Overlay
    
    @ViewBuilder
    private func reminderOverlay() -> some View {
        Color.black.opacity(0.45).ignoresSafeArea().onTapGesture { withAnimation(.spring()) { showReminderPopup = false } }
        VStack(spacing: 0) {
            
            // Header
            HStack(spacing: 10) {
                ZStack { Circle().fill(DS.indigoMuted).frame(width: 36, height: 36); Image(systemName: "bell.badge.fill").font(.system(size: 15, weight: .semibold)).foregroundStyle(DS.brandGradient) }
                Text("Reminder").font(.system(size: 16, weight: .bold)).foregroundColor(DS.textPrimary)
                Spacer()
                Button(action: { withAnimation(.spring()) { showReminderPopup = false } }) { Image(systemName: "xmark.circle.fill").font(.system(size: 22)).foregroundColor(DS.textTertiary) }
            }.padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 14).background(DS.bgSurface)
            
            Divider().background(DS.border)
            
            // Body - Fix Frame 250px
            ZStack {
                DS.bgSurface
                
                if activeReminders.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "bell.slash").font(.system(size: 30)).foregroundColor(DS.textTertiary)
                        Text("Belum ada task/schedule").font(.system(size: 14)).foregroundColor(DS.textSecondary)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(activeReminders, id: \.self) { msg in
                                HStack(alignment: .top, spacing: 12) {
                                    Circle().fill(DS.indigo).frame(width: 8, height: 8).padding(.top, 6)
                                    Text(msg).font(.system(size: 14)).foregroundColor(DS.textPrimary).fixedSize(horizontal: false, vertical: true)
                                    Spacer(minLength: 0) // Memaksa teks merata ke kiri
                                }
                                .padding(.horizontal, 18).padding(.vertical, 12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                if msg != activeReminders.last { Divider().background(DS.border).padding(.horizontal, 18) }
                            }
                        }
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .frame(height: 250) // Master height yang terfiksasi agar bentuknya tidak berubah
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: DS.indigo.opacity(0.15), radius: 24, y: 8)
        .shadow(color: Color.black.opacity(0.12), radius: 8, y: 4)
        .padding(.horizontal, 24)
        .transition(.scale(scale: 0.94).combined(with: .opacity))
    }

    @ToolbarContentBuilder
    private func toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            HStack(spacing: 16) {
                Button(action: { withAnimation { viewModel.activeEvent = nil } }) { HStack(spacing: 4) { Image(systemName: "chevron.left").font(.system(size: 14, weight: .bold)); Text("Lobi").font(.system(size: 15, weight: .semibold)) }.foregroundColor(DS.indigo) }
            }
        }
        
        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: 14) {
                if let event = viewModel.activeEvent {
                    if event.isProfessional {
                        Button(action: {
                            // Menghilangkan titik merah & update status
                            hasSeenReminders = true
                            withAnimation(.spring()) { showReminderPopup = true }
                        }) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(activeReminders.isEmpty ? DS.textTertiary : DS.indigo)
                                
                                if !activeReminders.isEmpty && !hasSeenReminders {
                                    Circle().fill(DS.danger).frame(width: 8, height: 8).offset(x: 2, y: -2)
                                }
                            }
                        }
                    } else {
                        Button(action: { showProAlert = true }) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: "bell.fill").font(.system(size: 16)).foregroundColor(DS.textTertiary)
                                Image(systemName: "lock.fill").font(.system(size: 10)).foregroundColor(DS.warning).offset(x: 4, y: -2)
                            }
                        }
                    }
                }
                Button(action: { withAnimation { showSearchOverlay = true } }) {
                    Image(systemName: "magnifyingglass").font(.system(size: 14, weight: .bold)).foregroundColor(DS.indigo).frame(width: 32, height: 32).background(Circle().fill(DS.indigoMuted))
                }
            }
        }
    }
    
    private func checkRemindersStatus() {
        let now = Date()
        let calendar = Calendar.current
        let currentUserName = viewModel.currentUser?.name ?? ""
        let currentUserId = viewModel.currentUser?.id.uuidString ?? "unknown"
        let eventIdStr = viewModel.activeEvent?.id.uuidString ?? "global"
        
        var gathered: [String] = []
        var gatheredIds: [String] = [] // KUNCI FIX: Gunakan ID untuk membandingkan, bukan string teks (karena detik selalu berubah)
        
        // 1. Kumpulkan Task
        for task in viewModel.getEventTasks().filter({ $0.status != .done && $0.assignedTo == currentUserName }) {
            let days = calendar.dateComponents([.day], from: now, to: task.deadline).day ?? 0
            let rem = String(describing: task.reminder).lowercased()
            if !rem.contains("off") && !rem.contains("tidak") && task.deadline > now && days <= 7 {
                let timeStr = formatTimeRemaining(from: now, to: task.deadline)
                if (rem.contains("3") && days <= 3) || (rem.contains("2") && days <= 2) || (!rem.contains("3") && !rem.contains("2")) {
                    gathered.append("Task: \(task.title)\nTime left: \(timeStr)")
                    gatheredIds.append("TASK_\(task.id.uuidString)")
                }
            }
        }
        
        // 2. Kumpulkan Schedule
        for schedule in viewModel.schedules.filter({ s in
            s.eventId == viewModel.activeEvent?.id &&
            (s.assignedTo.contains("General") ||
             s.assignedTo.contains(viewModel.currentUserDivision) ||
             ((viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator) && s.assignedTo.contains("Core")))
        }) {
            let days = calendar.dateComponents([.day], from: now, to: schedule.date).day ?? 0
            let rem = String(describing: schedule.reminder).lowercased()
            if !rem.contains("off") && !rem.contains("tidak") && schedule.date > now && days <= 7 {
                let timeStr = formatTimeRemaining(from: now, to: schedule.date)
                if (rem.contains("3") && days <= 3) || (rem.contains("2") && days <= 2) || (!rem.contains("3") && !rem.contains("2")) {
                    gathered.append("Schedule: \(schedule.title)\nStarts in: \(timeStr)")
                    gatheredIds.append("SCHED_\(schedule.id.uuidString)")
                }
            }
        }
        
        activeReminders = gathered
        
        // 3. LOGIKA PERBANDINGAN BARU (Berdasarkan ID)
        let savedRemindersKey = "savedRemindersIDs_\(currentUserId)_\(eventIdStr)"
        let lastSavedIds = UserDefaults.standard.stringArray(forKey: savedRemindersKey) ?? []
        
        let hasNewItems = !gatheredIds.isEmpty && !gatheredIds.allSatisfy { lastSavedIds.contains($0) }
        
        if hasNewItems {
            // Ada notif baru yang belum pernah muncul!
            hasSeenReminders = true // Matikan titik merah karena popup langsung muncul
            UserDefaults.standard.set(gatheredIds, forKey: savedRemindersKey) // Simpan agar tidak terdeteksi baru lagi
            
            withAnimation(.spring()) {
                showReminderPopup = true
            }
        } else {
            // Tidak ada data baru. Pastikan titik merah tidak nyala
            hasSeenReminders = true
            // Sync data kalau ada tugas yang dihapus/selesai agar lastSavedIds tetap up-to-date
            if gatheredIds != lastSavedIds {
                UserDefaults.standard.set(gatheredIds, forKey: savedRemindersKey)
            }
        }
    }
    
    private func formatTimeRemaining(from now: Date, to target: Date) -> String {
        let c = Calendar.current.dateComponents([.day, .hour, .minute, .second], from: now, to: target)
        let d = c.day ?? 0; let h = c.hour ?? 0; let m = c.minute ?? 0; let s = c.second ?? 0
        if d > 0 { return "\(d) days \(h) hours \(m) minutes" } else if h > 0 { return "\(h) hours \(m) minutes \(s) seconds" } else { return "\(m) minutes \(s) seconds" }
    }
}

// MARK: ini extension AppViewModel jangan dihapus, di hapus g jalan app e
extension AppViewModel {
    func getRoleLabel() -> String {
        switch currentUserRole { case .owner: return "Owner"; case .coordinator: return "Coordinator"; case .member: return "Member" }
    }
}
