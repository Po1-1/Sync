//
//  EventSelectionView.swift
//  async
//

import SwiftUI

private enum ESel {
    static let indigo        = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight   = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoDark    = Color(red: 0.20, green: 0.24, blue: 0.70)
    static let indigoMuted   = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let indigoSubtle  = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.07)
    static let purple        = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let purpleLight   = Color(red: 0.72, green: 0.47, blue: 0.97)
    static let purpleMuted   = Color(red: 0.58, green: 0.28, blue: 0.90).opacity(0.12)
    static let success       = Color(red: 0.13, green: 0.73, blue: 0.53)
    static let warning       = Color(red: 0.97, green: 0.56, blue: 0.18)

    static let bgPrimary  = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1)
        : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1)
    })
    static let bgSurface  = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1)
        : .white
    })
    static let bgElevated = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.17, green: 0.17, blue: 0.24, alpha: 1)
        : UIColor(red: 0.95, green: 0.95, blue: 0.99, alpha: 1)
    })
    static let textPrimary   = Color(UIColor.label)
    static let textSecondary = Color(UIColor.secondaryLabel)
    static let textTertiary  = Color(UIColor.tertiaryLabel)
    static let border        = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(white: 1, alpha: 0.07) : UIColor(white: 0, alpha: 0.07)
    })

    static let brand = LinearGradient(
        colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let brandH = LinearGradient(
        colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)
}

struct EventSelectionView: View {
    @EnvironmentObject var viewModel: AppViewModel

    @State private var showingCreate  = false
    @State private var showingJoin    = false
    @State private var showingProfile = false
    @State private var selectedTab    = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            eventHomeView
                .tabItem {
                    Image(systemName: "list.bullet.rectangle.portrait")
                    Text("Event")
                }
                .tag(0)
            
            ChatRoomView()
                .tabItem {
                    Image(systemName: "message.fill")
                    Text("Global Chat")
                }
                .tag(1)
            
            GlobalScheduleView()
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Global Schedule")
                }
                .tag(2)
        }
        .tint(ESel.indigo)
    }

    private var eventHomeView: some View {
        NavigationStack {
            ZStack {
                ESel.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        welcomeHero
                        eventListSection
                        actionSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("SynC")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingProfile = true }) {
                        ZStack {
                            Circle()
                                .fill(ESel.indigoMuted)
                                .frame(width: 34, height: 34)
                            Image(systemName: "person.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(ESel.brand)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingCreate)  { CreateEventView() }
        .sheet(isPresented: $showingJoin)    { JoinEventView() }
        .sheet(isPresented: $showingProfile) { ProfileView() }
    }

    private var welcomeHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(ESel.brand)

            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 130, height: 130)
                .blur(radius: 18)
                .offset(x: 100, y: -20)

            Circle()
                .fill(ESel.purpleLight.opacity(0.25))
                .frame(width: 100, height: 100)
                .blur(radius: 20)
                .offset(x: 150, y: 20)

            GeometryReader { geo in
                Canvas { ctx, size in
                    for row in stride(from: 0, through: size.height, by: 20) {
                        for col in stride(from: 0, through: size.width, by: 20) {
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: col, y: row, width: 2, height: 2)),
                                with: .color(.white.opacity(0.06))
                            )
                        }
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            HStack(alignment: .center, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Welcome,")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.75))
                    Text(viewModel.currentUser?.name ?? "—")
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .minimumScaleFactor(0.75)
                }
                .frame(maxHeight: .infinity)
                .padding(.vertical, 22)

                Spacer()

                let count = viewModel.userEvents.count
                VStack(spacing: 4) {
                    Spacer()
                    Text("\(count)")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Text(count == 1 ? "event" : "events")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.72))
                    Spacer()
                }
                .frame(width: 80)
                .frame(maxHeight: .infinity)
                .background(Color.white.opacity(0.14))
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 20,
                        topTrailingRadius: 20
                    )
                )
            }
            .padding(.leading, 20)
        }
        .shadow(color: ESel.indigo.opacity(0.28), radius: 18, x: 0, y: 8)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - POIN 7: Merapikan Event Selection (Group by Role)
    private var eventListSection: some View {
        VStack(spacing: 12) {
            HStack {
                sectionHeader(title: "Kepanitiaan Saya", icon: "list.bullet.below.rectangle")
                Spacer()
                if !viewModel.userEvents.isEmpty {
                    Text("\(viewModel.userEvents.count)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(ESel.indigo)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(ESel.indigoMuted)
                        .clipShape(Capsule())
                }
            }

            if viewModel.userEvents.isEmpty {
                emptyEventsCard
            } else {
                // Proses Grouping Data Event Berdasarkan Jabatan
                let groupedEvents = Dictionary(grouping: viewModel.userEvents) { event in
                    viewModel.getRoleString(for: event)
                }
                // Urutan Jabatan yang ingin ditampilkan
                let rolesOrder = ["Owner", "Coordinator", "Core", "Member"]

                VStack(spacing: 20) {
                    ForEach(rolesOrder, id: \.self) { role in
                        if let eventsInRole = groupedEvents[role], !eventsInRole.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                // Judul Section (contoh: "Sebagai Owner")
                                Text("Sebagai \(role)")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(ESel.textSecondary)
                                    .padding(.leading, 4)

                                // List Event dalam Jabatan tersebut
                                ForEach(eventsInRole) { event in
                                    Button(action: { viewModel.selectEvent(event) }) {
                                        HStack(spacing: 14) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                                    .fill(ESel.brand)
                                                    .frame(width: 46, height: 46)
                                                    .shadow(color: ESel.indigo.opacity(0.22), radius: 6, y: 3)
                                                Image(systemName: "flag.2.crossed.fill")
                                                    .font(.system(size: 18, weight: .semibold))
                                                    .foregroundColor(.white)
                                            }

                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(event.name)
                                                    .font(.system(size: 15, weight: .semibold))
                                                    .foregroundColor(ESel.textPrimary)
                                                    .lineLimit(1)

                                                HStack(spacing: 6) {
                                                    Text(role)
                                                        .font(.system(size: 11, weight: .bold))
                                                        .foregroundColor(ESel.indigo)
                                                        .padding(.horizontal, 7).padding(.vertical, 2)
                                                        .background(ESel.indigoMuted)
                                                        .clipShape(Capsule())

                                                    if event.isProfessional {
                                                        Text("PRO")
                                                            .font(.system(size: 10, weight: .bold))
                                                            .foregroundColor(ESel.purple)
                                                            .padding(.horizontal, 7).padding(.vertical, 2)
                                                            .background(ESel.purpleMuted)
                                                            .clipShape(Capsule())
                                                    }

                                                    if event.isEnded {
                                                        Text("Selesai")
                                                            .font(.system(size: 10, weight: .bold))
                                                            .foregroundColor(ESel.success)
                                                            .padding(.horizontal, 7).padding(.vertical, 2)
                                                            .background(ESel.success.opacity(0.12))
                                                            .clipShape(Capsule())
                                                    }
                                                }
                                            }

                                            Spacer()

                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundColor(ESel.textTertiary)
                                        }
                                        .padding(14)
                                        .background(ESel.bgSurface)
                                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .stroke(ESel.border, lineWidth: 1)
                                        )
                                        .shadow(color: ESel.indigo.opacity(0.05), radius: 8, y: 3)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var emptyEventsCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(ESel.indigoMuted)
                    .frame(width: 60, height: 60)
                Image(systemName: "tray")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(ESel.brand)
            }
            VStack(spacing: 4) {
                Text("Belum ada kepanitiaan")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(ESel.textPrimary)
                Text("Buat atau gabung event untuk memulai.")
                    .font(.system(size: 13))
                    .foregroundColor(ESel.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .background(ESel.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(ESel.border, lineWidth: 1)
        )
    }

    private var actionSection: some View {
        VStack(spacing: 10) {
            sectionHeader(title: "Mulai", icon: "plus.circle")
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: { showingCreate = true }) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.20))
                            .frame(width: 38, height: 38)
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Buat Event Baru")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Text("Kamu akan menjadi owner")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.72))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white.opacity(0.70))
                }
                .padding(.horizontal, 18).padding(.vertical, 14)
                .background(ESel.brand)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: ESel.indigo.opacity(0.28), radius: 10, y: 5)
            }

            Button(action: { showingJoin = true }) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(ESel.indigoMuted)
                            .frame(width: 38, height: 38)
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ESel.brand)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Gabung Event yang Ada")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(ESel.textPrimary)
                        Text("Masukkan kode undangan")
                            .font(.system(size: 12))
                            .foregroundColor(ESel.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(ESel.textTertiary)
                }
                .padding(.horizontal, 18).padding(.vertical, 14)
                .background(ESel.bgSurface)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(ESel.indigo.opacity(0.18), lineWidth: 1.5)
                )
            }
        }
    }

    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 2)
                .fill(ESel.brand)
                .frame(width: 3, height: 16)
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(ESel.brand)
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(ESel.textSecondary)
                .textCase(.uppercase)
                .tracking(0.6)
        }
    }
}
