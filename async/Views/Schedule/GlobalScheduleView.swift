import SwiftUI

private enum GlobalCalDS {
    static let indigo      = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoMuted = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.10)
    static let purple      = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let border      = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(white: 1, alpha: 0.07) : UIColor(white: 0, alpha: 0.07)
    })
    static let surface     = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1)
        : .white
    })
    static let brandGradient = LinearGradient(
        colors: [indigo, purple], startPoint: .leading, endPoint: .trailing
    )
    
    static let eventColors: [Color] = [
        .red, .orange, .blue, .green, .purple, .pink, .teal, .cyan, .mint, .indigo, .yellow
    ]
}

struct GlobalScheduleView: View {
    @EnvironmentObject var viewModel: AppViewModel
    
    @State private var selectedDate  = Date()
    @State private var currentMonth  = Date()
    @State private var filterMode    = "Kalender"

    let columns = Array(repeating: GridItem(.flexible()), count: 7)

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segment Picker
                Picker("Filter Jadwal", selection: $filterMode) {
                    Text("Kalender").tag("Kalender")
                    Text("3 Hari").tag("3 Hari")
                    Text("7 Hari").tag("7 Hari")
                    Text("Semua").tag("Semua")
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .onAppear {
                    UISegmentedControl.appearance().selectedSegmentTintColor =
                        UIColor(red: 0.29, green: 0.34, blue: 0.90, alpha: 1)
                    UISegmentedControl.appearance().setTitleTextAttributes(
                        [.foregroundColor: UIColor.white], for: .selected)
                    UISegmentedControl.appearance().setTitleTextAttributes(
                        [.foregroundColor: UIColor(red: 0.29, green: 0.34, blue: 0.90, alpha: 0.7)], for: .normal)
                }

                if filterMode == "Kalender" {
                    globalCalendarCard
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                }

                List {
                    let baseSchedules = viewModel.globalSchedules.filter { isScheduleVisible($0) }
                    
                    let filteredSchedules = baseSchedules.filter { s in
                        let cal   = Calendar.current
                        let now   = Date()
                        let today = cal.startOfDay(for: now)

                        switch filterMode {
                        case "Kalender": return cal.isDate(s.date, inSameDayAs: selectedDate)
                        case "3 Hari":  return s.endDate >= now && s.date <= cal.date(byAdding: .day, value: 3, to: today)!
                        case "7 Hari":  return s.endDate >= now && s.date <= cal.date(byAdding: .day, value: 7, to: today)!
                        default:        return s.endDate >= now
                        }
                    }.sorted { $0.date < $1.date }

                    if filteredSchedules.isEmpty {
                        HStack(spacing: 10) {
                            Image(systemName: "calendar.badge.exclamationmark")
                                .foregroundColor(GlobalCalDS.indigo.opacity(0.35))
                            Text(getEmptyMessage())
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 12)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(filteredSchedules) { schedule in
                            GlobalScheduleRowView(schedule: schedule)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Global Schedule")
            .background(Color(UIColor.systemGroupedBackground))
        }
    }
    
    // MARK: - Global Calendar Card
    private var globalCalendarCard: some View {
        VStack(spacing: 14) {
            // Month Navigation
            HStack {
                Button(action: {
                    currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(GlobalCalDS.indigo)
                        .padding(9)
                        .background(GlobalCalDS.indigoMuted)
                        .clipShape(Circle())
                }

                Spacer()

                Text(monthYearString(from: currentMonth))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(GlobalCalDS.brandGradient)

                Spacer()

                Button(action: {
                    currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(GlobalCalDS.indigo)
                        .padding(9)
                        .background(GlobalCalDS.indigoMuted)
                        .clipShape(Circle())
                }
            }

            // Weekday headers
            HStack {
                ForEach(["M", "S", "S", "R", "K", "J", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(GlobalCalDS.indigo.opacity(0.40))
                        .frame(maxWidth: .infinity)
                }
            }

            Divider().background(GlobalCalDS.border)

            // Day grid
            let days = generateDaysInMonth(for: currentMonth)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(0..<days.count, id: \.self) { index in
                    if let date = days[index] {
                        let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                        let isToday    = Calendar.current.isDateInToday(date)

                        VStack(spacing: 3) {
                            ZStack {
                                if isSelected {
                                    Circle()
                                        .fill(LinearGradient(colors: [GlobalCalDS.indigo, GlobalCalDS.purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 32, height: 32)
                                        .shadow(color: GlobalCalDS.indigo.opacity(0.28), radius: 4, y: 2)
                                } else if isToday {
                                    Circle()
                                        .strokeBorder(GlobalCalDS.indigo.opacity(0.50), lineWidth: 1.5)
                                        .frame(width: 32, height: 32)
                                }
                                Text("\(Calendar.current.component(.day, from: date))")
                                    .font(.system(size: 13, weight: isSelected ? .bold : (isToday ? .semibold : .regular)))
                                    .foregroundColor(isSelected ? .white : isToday ? GlobalCalDS.indigo : .primary)
                            }
                            .frame(width: 32, height: 32)
                            .onTapGesture { selectedDate = date }

                            // Menampilkan dot berwarna untuk setiap event yang ada schedule-nya
                            let eventIds = eventIdsWithSchedule(on: date)
                            if !eventIds.isEmpty {
                                HStack(spacing: 2) {
                                    // Batasi maksimal 3 dot
                                    ForEach(Array(eventIds.prefix(3)), id: \.self) { eId in
                                        Circle()
                                            .fill(isSelected ? Color.white.opacity(0.90) : colorForEvent(eId))
                                            .frame(width: 4, height: 4)
                                    }
                                }
                            } else {
                                Circle().fill(Color.clear).frame(width: 4, height: 4)
                            }
                        }
                    } else {
                        Color.clear.frame(width: 32, height: 32)
                    }
                }
            }
        }
        .padding(18)
        .background(GlobalCalDS.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(GlobalCalDS.border, lineWidth: 1)
        )
        .shadow(color: GlobalCalDS.indigo.opacity(0.07), radius: 10, y: 4)
    }

    // MARK: - Helpers

    func monthYearString(from date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "MMMM yyyy"
        return f.string(from: date)
    }

    func getEmptyMessage() -> String {
        switch filterMode {
        case "Kalender": return "Tidak ada agenda untuk tanggal ini."
        case "3 Hari":   return "Tidak ada jadwal mendatang dalam 3 hari ke depan."
        case "7 Hari":   return "Tidak ada jadwal mendatang dalam 7 hari ke depan."
        default:         return "Tidak ada jadwal mendatang yang ditemukan."
        }
    }

    func generateDaysInMonth(for date: Date) -> [Date?] {
        var days: [Date?] = []
        let cal = Calendar.current
        guard let start = cal.date(from: cal.dateComponents([.year, .month], from: date)) else { return [] }
        let firstWeekday = cal.component(.weekday, from: start)
        for _ in 0..<(firstWeekday - 1) { days.append(nil) }
        guard let range = cal.range(of: .day, in: .month, for: start) else { return [] }
        for day in range {
            if let d = cal.date(byAdding: .day, value: day - 1, to: start) { days.append(d) }
        }
        return days
    }

    // Filter global: jadwal terlihat jika user merupakan bagian dari event & divisi yang tepat
    func isScheduleVisible(_ schedule: Schedule) -> Bool {
        guard let event = viewModel.events.first(where: { $0.id == schedule.eventId }) else { return false }
        guard viewModel.userEvents.contains(where: { $0.id == event.id }) else { return false }
        
        guard let currentUser = viewModel.currentUser,
              let member = viewModel.members.first(where: { $0.eventId == event.id && $0.userId == currentUser.id }) else {
            return false
        }
        
        let role = member.role
        let division = member.division
        
        return schedule.assignedTo.contains("General") ||
               schedule.assignedTo.contains(division) ||
               ((role == .owner || role == .coordinator) && schedule.assignedTo.contains("Core")) ||
               schedule.creatorId == currentUser.id
    }
    
    // Mendapatkan eventId dari schedule yang ada di tanggal tertentu
    func eventIdsWithSchedule(on date: Date) -> [UUID] {
        let schedules = viewModel.globalSchedules.filter {
            Calendar.current.isDate($0.date, inSameDayAs: date) && isScheduleVisible($0)
        }
        let uniqueEventIds = Array(Set(schedules.map { $0.eventId })).sorted(by: { $0.uuidString < $1.uuidString })
        return uniqueEventIds
    }
    
    func colorForEvent(_ eventId: UUID) -> Color {
        let hash = abs(eventId.hashValue)
        return GlobalCalDS.eventColors[hash % GlobalCalDS.eventColors.count]
    }
}

// MARK: - Global Schedule Row View
struct GlobalScheduleRowView: View {
    @EnvironmentObject var viewModel: AppViewModel
    var schedule: Schedule

    var body: some View {
        let event = viewModel.events.first(where: { $0.id == schedule.eventId })
        let hash = abs(schedule.eventId.hashValue)
        let eventColor = GlobalCalDS.eventColors[hash % GlobalCalDS.eventColors.count]
        
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(eventColor.opacity(0.15))
                    .frame(width: 38, height: 38)
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(eventColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(schedule.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                HStack(spacing: 6) {
                    if let eventName = event?.name {
                        Text(eventName)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(eventColor)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(eventColor.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    
                    Text("\(schedule.date.formatted(date: .omitted, time: .shortened)) - \(schedule.endDate.formatted(date: .omitted, time: .shortened))")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                if !schedule.location.isEmpty {
                    Text(schedule.location)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

