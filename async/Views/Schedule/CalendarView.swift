//
//  CalendarView.swift
//  async
//
//  Updated — Indigo/Purple DS palette (matches DashboardView)
//

import SwiftUI

private enum CalDS {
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
    static let bgElevated  = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.17, green: 0.17, blue: 0.24, alpha: 1)
        : UIColor(red: 0.95, green: 0.95, blue: 0.99, alpha: 1)
    })

    static let brandGradient = LinearGradient(
        colors: [indigo, purple], startPoint: .leading, endPoint: .trailing
    )
}

struct CalendarView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showingAddSchedule = false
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
                    calendarCard
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                }

                List {
                    let baseSchedules = viewModel.schedules.filter { s in
                        s.eventId == viewModel.activeEvent?.id &&
                        (s.assignedTo.contains("General") ||
                         s.assignedTo.contains(viewModel.currentUserDivision) ||
                         ((viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator) && s.assignedTo.contains("Core")) ||
                         s.creatorId == viewModel.currentUser?.id)
                    }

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
                                .foregroundColor(CalDS.indigo.opacity(0.35))
                            Text(getEmptyMessage())
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 12)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(filteredSchedules) { schedule in
                            let isEnded = viewModel.activeEvent?.isEnded ?? false
                            if !isEnded && (viewModel.currentUserRole == .owner || schedule.creatorId == viewModel.currentUser?.id) {
                                NavigationLink(destination: EditScheduleView(schedule: schedule)) {
                                    ScheduleRowView(schedule: schedule)
                                }
                            } else {
                                ScheduleRowView(schedule: schedule)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Calendar")
            .toolbar {
                let isEnded = viewModel.activeEvent?.isEnded ?? false
                if !isEnded && (viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator) {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingAddSchedule = true }) {
                            ZStack {
                                Circle()
                                    .fill(CalDS.indigoMuted)
                                    .frame(width: 30, height: 30)
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(CalDS.brandGradient)
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddSchedule) {
                AddScheduleView(initialDate: filterMode == "Kalender" ? selectedDate : Date())
            }
        }
    }

    // MARK: - Calendar Card

    private var calendarCard: some View {
        VStack(spacing: 14) {
            // Month Navigation
            HStack {
                Button(action: {
                    currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(CalDS.indigo)
                        .padding(9)
                        .background(CalDS.indigoMuted)
                        .clipShape(Circle())
                }

                Spacer()

                Text(monthYearString(from: currentMonth))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(CalDS.brandGradient)

                Spacer()

                Button(action: {
                    currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(CalDS.indigo)
                        .padding(9)
                        .background(CalDS.indigoMuted)
                        .clipShape(Circle())
                }
            }

            // Weekday headers
            HStack {
                ForEach(["M", "S", "S", "R", "K", "J", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(CalDS.indigo.opacity(0.40))
                        .frame(maxWidth: .infinity)
                }
            }

            Divider().background(CalDS.border)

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
                                        .fill(LinearGradient(colors: [CalDS.indigo, CalDS.purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 32, height: 32)
                                        .shadow(color: CalDS.indigo.opacity(0.28), radius: 4, y: 2)
                                } else if isToday {
                                    Circle()
                                        .strokeBorder(CalDS.indigo.opacity(0.50), lineWidth: 1.5)
                                        .frame(width: 32, height: 32)
                                }
                                Text("\(Calendar.current.component(.day, from: date))")
                                    .font(.system(size: 13, weight: isSelected ? .bold : (isToday ? .semibold : .regular)))
                                    .foregroundColor(isSelected ? .white : isToday ? CalDS.indigo : .primary)
                            }
                            .frame(width: 32, height: 32)
                            .onTapGesture { selectedDate = date }

                            if hasSchedule(on: date) {
                                Circle()
                                    .fill(isSelected ? Color.white.opacity(0.90) : CalDS.indigoLight)
                                    .frame(width: 4, height: 4)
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
        .background(CalDS.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(CalDS.border, lineWidth: 1)
        )
        .shadow(color: CalDS.indigo.opacity(0.07), radius: 10, y: 4)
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

    func hasSchedule(on date: Date) -> Bool {
        viewModel.schedules.contains { s in
            Calendar.current.isDate(s.date, inSameDayAs: date) &&
            s.eventId == viewModel.activeEvent?.id &&
            (s.assignedTo.contains("General") ||
             s.assignedTo.contains(viewModel.currentUserDivision) ||
             ((viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator) && s.assignedTo.contains("Core")) ||
             s.creatorId == viewModel.currentUser?.id)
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
}

// MARK: - Schedule Row View

struct ScheduleRowView: View {
    var schedule: Schedule

    private let indigo  = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple  = Color(red: 0.58, green: 0.28, blue: 0.90)
    private let indigoMuted = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.10)

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(indigoMuted)
                    .frame(width: 38, height: 38)
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(colors: [indigo, purple], startPoint: .top, endPoint: .bottom)
                    )
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(schedule.title)
                    .font(.system(size: 15, weight: .semibold))

                HStack(spacing: 6) {
                    Image(systemName: "calendar").font(.system(size: 10))
                    Text(schedule.date, style: .date)
                    Text("·").foregroundColor(indigo.opacity(0.4))
                    Image(systemName: "clock").font(.system(size: 10))
                    Text(schedule.date, style: .time)
                    Text("–")
                    Text(schedule.endDate, style: .time)
                }
                .font(.system(size: 12))
                .foregroundColor(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(schedule.assignedTo, id: \.self) { target in
                            Text(target == "General" ? "Semua" : (target == "Core" ? "Inti" : target))
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(indigo)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(indigoMuted)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
