//
//  ProfileView.swift
//  async
//

import SwiftUI

private enum DS {
    static let indigo        = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let purple        = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let danger        = Color(red: 0.94, green: 0.27, blue: 0.27)
    static let indigoMuted   = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let bgPrimary     = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1)
        : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1)
    })
    static let bgSurface     = Color(UIColor { t in t.userInterfaceStyle == .dark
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
    static let brandGradient = LinearGradient(
        colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
}

struct ProfileView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss // Untuk memfasilitasi back nav jika dipanggil dari Lobi secara sheet
    
    @State private var showingEditProfile  = false
    @State private var showingLogoutAlert  = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                DS.bgPrimary.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        
                        // MARK: - Center Profile Header
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(DS.indigoMuted)
                                    .frame(width: 90, height: 90)
                                    .shadow(color: DS.indigo.opacity(0.10), radius: 10, y: 5)
                                
                                Text(String((viewModel.currentUser?.name ?? "U").prefix(1)).uppercased())
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundStyle(DS.brandGradient)
                            }
                            
                            VStack(spacing: 6) {
                                Text(viewModel.currentUser?.name ?? "Nama User")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(DS.textPrimary)
                                
                                Text(viewModel.currentUser?.email ?? "email@uc.ac.id")
                                    .font(.system(size: 14))
                                    .foregroundColor(DS.textSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                        
                        // MARK: - Account Settings
                        VStack(spacing: 12) {
                            DSSectionHeaderProfile(title: "Account Settings")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Button(action: { showingEditProfile = true }) {
                                profileRow(icon: "pencil", title: "Edit Profile", subtitle: "Change username and password", gradient: DS.brandGradient)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            // Logout row
                            Button(action: { showingLogoutAlert = true }) {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(DS.danger.opacity(0.12))
                                            .frame(width: 44, height: 44)
                                        Image(systemName: "rectangle.portrait.and.arrow.right.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(DS.danger)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Logout")
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(DS.danger)
                                        Text("Logout and change account")
                                            .font(.system(size: 12))
                                            .foregroundColor(DS.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(DS.textTertiary)
                                }
                                .padding(14)
                                .background(DS.bgSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(DS.danger.opacity(0.25), lineWidth: 1.5)
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
                .navigationTitle("Profile")
                .navigationBarTitleDisplayMode(.inline)
                // Hanya Sembunyikan Back Button jika di Tab Bar Event (activeEvent != nil)
                .navigationBarBackButtonHidden(viewModel.activeEvent != nil)
                .toolbar {
                    // Munculkan tombol manual "Kembali" jika dibuka di EventSelectionView/Lobi
                    if viewModel.activeEvent == nil {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: { dismiss() }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 16, weight: .bold))
                                    Text("Kembali")
                                }
                                .foregroundColor(DS.indigo)
                            }
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditProfile) { EditProfileView() }
        .alert("Keluar dari Akun?", isPresented: $showingLogoutAlert) {
            Button("Batal", role: .cancel) { }
            Button("Logout", role: .destructive) { viewModel.logout() }
        } message: {
            Text("Anda harus login kembali untuk mengakses kepanitiaan Anda.")
        }
    }

    @ViewBuilder
    private func profileRow(icon: String, title: String, subtitle: String, gradient: LinearGradient, trailing: AnyView? = nil) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(gradient).frame(width: 44, height: 44).shadow(color: DS.indigo.opacity(0.20), radius: 5, y: 2)
                Image(systemName: icon).font(.system(size: 18, weight: .semibold)).foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 15, weight: .semibold)).foregroundColor(DS.textPrimary)
                Text(subtitle).font(.system(size: 12)).foregroundColor(DS.textSecondary)
            }
            Spacer()
            if let trailing = trailing { trailing }
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundColor(DS.textTertiary)
        }
        .padding(14).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(DS.border, lineWidth: 1)).shadow(color: DS.indigo.opacity(0.04), radius: 6, y: 2)
    }
}

// Komponen Pembantu Khusus ProfileView
struct DSSectionHeaderProfile: View {
    let title: String
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2).fill(DS.brandGradient).frame(width: 3, height: 16)
            Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(DS.textSecondary).textCase(.uppercase).tracking(0.6)
        }
    }
}
