//
//  MainTabView.swift
//  async
//

import SwiftUI

// MARK: - Root Navigasi (Pengatur Lapis Luar & Dalam)
struct MainTabView: View {
    @EnvironmentObject var viewModel: AppViewModel

    var body: some View {
        // Jika sedang membuka sebuah event
        if viewModel.activeEvent != nil {
            InnerEventTabView()
        } else {
            // Jika berada di Lobi (Global)
            OuterGlobalTabView()
        }
    }
}

// MARK: - Lapis Luar (Setelah Login)
struct OuterGlobalTabView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            EventSelectionView()
                .tabItem { Label("Events", systemImage: "flag.2.crossed.fill") }
                .tag(0)

            ChatRoomView()
                .tabItem { Label("Chats", systemImage: "message.fill") }
                .tag(1)

            CalendarView()
                .tabItem { Label("Calendar", systemImage: "calendar") }
                .tag(2)
        }
        .accentColor(Color(red: 0.29, green: 0.34, blue: 0.90))
        .onAppear { styleTabBar() }
    }
}

// MARK: - Lapis Dalam (Saat Masuk ke Event)
struct InnerEventTabView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var selectedTab = 0

    var body: some View {
        // Ambil event dengan aman
        if let event = viewModel.activeEvent {
            // Jika event sudah berakhir, hanya tampilkan Dashboard
            if event.isEnded {
                DashboardView()
            } else {
                // Jika event aktif, tampilkan TabView lengkap
                TabView(selection: $selectedTab) {
                    DashboardView()
                        .tabItem { Label("Dashboard", systemImage: "house.fill") }
                        .tag(0)

                    EventGroupChatListView(event: event)
                        .tabItem { Label("Chat", systemImage: "message.fill") }
                        .tag(1)

                    TaskListView()
                        .tabItem { Label("Tasks", systemImage: "checklist") }
                        .tag(2)

                    CalendarView()
                        .tabItem { Label("Schedule", systemImage: "calendar") }
                        .tag(3)

                    ProfileView()
                        .tabItem { Label("Profile", systemImage: "person.fill") }
                        .tag(4)
                }
                .accentColor(Color(red: 0.29, green: 0.34, blue: 0.90))
                .onAppear { styleTabBar() }
            }
        } else {
            // Fallback jika event tiba-tiba nil (mencegah crash)
            Color.clear
        }
    }
}

// Fungsi styling Tab Bar
private func styleTabBar() {
    let appearance = UITabBarAppearance()
    appearance.configureWithOpaqueBackground()
    appearance.backgroundColor = UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1)
            : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1)
    }
    appearance.shadowColor = UIColor(red: 0.29, green: 0.34, blue: 0.90, alpha: 0.14)
    
    let selectedColor = UIColor(red: 0.29, green: 0.34, blue: 0.90, alpha: 1)
    appearance.stackedLayoutAppearance.selected.iconColor = selectedColor
    appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
        .foregroundColor: selectedColor, .font: UIFont.systemFont(ofSize: 10, weight: .semibold)
    ]
    
    let normalColor = UIColor.secondaryLabel
    appearance.stackedLayoutAppearance.normal.iconColor = normalColor
    appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
        .foregroundColor: normalColor, .font: UIFont.systemFont(ofSize: 10, weight: .regular)
    ]
    
    UITabBar.appearance().standardAppearance = appearance
    UITabBar.appearance().scrollEdgeAppearance = appearance
}
