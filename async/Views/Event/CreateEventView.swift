//
//  CreateEventView.swift
//  async
//

import SwiftUI

private enum DS {
    static let indigo        = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight   = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoDark    = Color(red: 0.20, green: 0.24, blue: 0.70)
    static let indigoMuted   = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let indigoSubtle  = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.07)
    static let purple        = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let purpleLight   = Color(red: 0.72, green: 0.47, blue: 0.97)
    static let purpleMuted   = Color(red: 0.58, green: 0.28, blue: 0.90).opacity(0.12)
    static let success       = Color(red: 0.13, green: 0.73, blue: 0.53)
    static let successMuted  = Color(red: 0.13, green: 0.73, blue: 0.53).opacity(0.12)
    static let warning       = Color(red: 0.97, green: 0.56, blue: 0.18)
    static let warningMuted  = Color(red: 0.97, green: 0.56, blue: 0.18).opacity(0.12)
    static let danger        = Color(red: 0.94, green: 0.27, blue: 0.27)

    static let bgPrimary     = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1)
        : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1)
    })
    static let bgSurface     = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.13, green: 0.13, blue: 0.18, alpha: 1)
        : UIColor.white
    })
    static let bgElevated    = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.17, green: 0.17, blue: 0.24, alpha: 1)
        : UIColor(red: 0.95, green: 0.95, blue: 0.99, alpha: 1)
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

struct CreateEventView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var eventName = ""
    @State private var isProfessional = false
    @State private var showMidtrans = false
    @State private var snapToken = ""
    @State private var isLoadingPayment = false

    // State untuk keamanan disable PRO
    @State private var showDisableProPopup    = false
    @State private var disableProPassword     = ""
    @State private var disableProErrorMessage: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {

                        // ── Hero banner
                        DSCard {
                            HStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(DS.indigoMuted)
                                        .frame(width: 52, height: 52)
                                    Image(systemName: "flag.2.crossed.fill")
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundStyle(DS.brandGradient)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Buat Kepanitiaan Baru")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(DS.textPrimary)
                                    Text("Isi detail kepanitiaan Anda")
                                        .font(.system(size: 13))
                                        .foregroundColor(DS.textSecondary)
                                }
                                Spacer()
                            }
                            .padding(18)
                        }

                        // ── Event Name
                        VStack(spacing: 12) {
                            DSSectionHeader(title: "Detail Event")
                                .frame(maxWidth: .infinity, alignment: .leading)

                            DSCard {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("Nama Event")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(DS.textSecondary)
                                        .textCase(.uppercase)
                                        .tracking(0.5)

                                    TextField("contoh: Festival Kampus 2026", text: $eventName)
                                        .font(.system(size: 15))
                                        .foregroundColor(DS.textPrimary)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 12)
                                        .background(DS.bgElevated)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(DS.border, lineWidth: 1)
                                        )
                                }
                                .padding(18)
                            }
                        }

                        // ── Plan Picker
                        VStack(spacing: 12) {
                            DSSectionHeader(title: "Pilih Paket")
                                .frame(maxWidth: .infinity, alignment: .leading)

                            // Free plan card
                            planCard(
                                icon: "checkmark.circle.fill",
                                title: "Free",
                                subtitle: "Fitur dasar manajemen kepanitiaan",
                                color: DS.textSecondary,
                                isSelected: !isProfessional
                            ) {
                                // Fitur Cegah Degrade Tanpa Warning
                                if isProfessional {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                        showDisableProPopup = true
                                    }
                                } else {
                                    isProfessional = false
                                }
                            }

                            // Pro plan card
                            proCard()
                        }

                        // ── Save button
                        Button(action: {
                            viewModel.createEvent(name: eventName, isProfessional: isProfessional)
                            dismiss()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill").font(.system(size: 16, weight: .semibold))
                                Text("Buat Kepanitiaan").font(.system(size: 15, weight: .bold))
                            }
                            .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(LinearGradient(colors: [DS.indigo, DS.purple], startPoint: .leading, endPoint: .trailing))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .shadow(color: DS.indigo.opacity(0.35), radius: 6, y: 3)
                        }
                        .opacity(eventName.isEmpty ? 0.45 : 1.0)
                        .disabled(eventName.isEmpty)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
                .navigationTitle("Event Baru")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Batal") { dismiss() }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(DS.textSecondary)
                    }
                }
                
                // Overlay Popup Warning
                if showDisableProPopup { disableProOverlay() }
            }
        }
        .sheet(isPresented: $showMidtrans) {
            MidtransPaymentView(
                snapToken: snapToken,
                isProfessional: $isProfessional,
                onPaymentSuccess: {
                    if !eventName.isEmpty {
                        viewModel.createEvent(name: eventName, isProfessional: true)
                        dismiss()
                    } else {
                        isProfessional = true
                        showMidtrans = false
                    }
                }
            )
        }
    }

    // MARK: - Subcomponents

    private func planCard(icon: String, title: String, subtitle: String, color: Color, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(color)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(DS.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(DS.textSecondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(isSelected ? DS.indigo : DS.border, lineWidth: isSelected ? 2 : 1.5)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(DS.indigo)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding(16)
            .background(DS.bgSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? DS.indigo.opacity(0.35) : DS.border, lineWidth: isSelected ? 1.5 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }

    @ViewBuilder
    private func proCard() -> some View {
        Button(action: {
            if !isProfessional {
                isLoadingPayment = true
                MidtransService.shared.fetchToken(amount: 50000) { token in
                    DispatchQueue.main.async {
                        isLoadingPayment = false
                        if let token = token { snapToken = token; showMidtrans = true }
                    }
                }
            } else {
                isProfessional = false
            }
        }) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(DS.purpleMuted)
                        .frame(width: 42, height: 42)
                    if isLoadingPayment {
                        ProgressView().tint(DS.purple).scaleEffect(0.75)
                    } else {
                        Image(systemName: "star.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(DS.purple)
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("Professional")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(DS.textPrimary)
                        DSBadge(label: "PRO", color: DS.purple)
                    }
                    Text("Progress tracker + auto-reminder · Rp 50.000")
                        .font(.system(size: 12))
                        .foregroundColor(DS.textSecondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(isProfessional ? DS.purple : DS.border, lineWidth: isProfessional ? 2 : 1.5)
                        .frame(width: 22, height: 22)
                    if isProfessional {
                        Circle().fill(DS.purple).frame(width: 12, height: 12)
                    }
                }
            }
            .padding(16)
            .background(DS.bgSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isProfessional ? DS.purple.opacity(0.35) : DS.border, lineWidth: isProfessional ? 1.5 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Disable PRO Overlay
    @ViewBuilder
    private func disableProOverlay() -> some View {
        Color.black.opacity(0.55).ignoresSafeArea().onTapGesture { closeDisableProPopup() }
        VStack {
            Spacer()
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    ZStack {
                        Circle().fill(DS.purpleMuted).frame(width: 64, height: 64)
                        Image(systemName: "star.slash.fill").font(.system(size: 26, weight: .semibold)).foregroundColor(DS.purple)
                    }
                    Text("Pilih Paket Free?").font(.system(size: 18, weight: .bold)).foregroundColor(DS.purple).multilineTextAlignment(.center)
                    VStack(spacing: 6) {
                        Text("Progress tracker real-time dan fitur PRO lainnya akan dinonaktifkan.").font(.system(size: 13)).foregroundColor(DS.textSecondary).multilineTextAlignment(.center)
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 12)).foregroundColor(DS.warning).padding(.top, 1)
                            Text("Jika kamu beralih ke Free Plan sekarang, kamu perlu **membayar ulang** jika ingin mengaktifkan kembali fitur PRO.").font(.system(size: 12)).foregroundColor(DS.warning).multilineTextAlignment(.leading)
                        }.padding(.horizontal, 14).padding(.vertical, 10).background(DS.warning.opacity(0.10)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(DS.warning.opacity(0.30), lineWidth: 1))
                    }
                }
                if let errorMessage = disableProErrorMessage {
                    HStack(spacing: 8) { Image(systemName: "exclamationmark.circle.fill").foregroundColor(DS.danger).font(.system(size: 13)); Text(errorMessage).font(.system(size: 13)).foregroundColor(DS.danger) }.padding(.horizontal, 14).padding(.vertical, 10).background(DS.danger.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                HStack(spacing: 10) { Image(systemName: "lock.fill").foregroundColor(DS.textTertiary).font(.system(size: 14)); SecureField("Masukkan password akun kamu", text: $disableProPassword).font(.system(size: 15)) }.padding(.horizontal, 16).padding(.vertical, 14).background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(DS.border, lineWidth: 1))
                HStack(spacing: 12) {
                    Button("Batal") { closeDisableProPopup() }.font(.system(size: 15, weight: .semibold)).foregroundColor(DS.textSecondary).frame(maxWidth: .infinity).padding(.vertical, 14).background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button("Lanjutkan (Free)") { verifyAndDisablePro() }.font(.system(size: 15, weight: .bold)).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14).background(LinearGradient(colors: [DS.purple, Color(red: 0.42, green: 0.18, blue: 0.72)], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).shadow(color: DS.purple.opacity(0.35), radius: 6, y: 3)
                }
            }
            .padding(24).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(DS.border, lineWidth: 1)).shadow(color: Color.black.opacity(0.20), radius: 30, y: 10).padding(.horizontal, 20).padding(.bottom, 24)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity)).animation(.spring(response: 0.4, dampingFraction: 0.8), value: showDisableProPopup).ignoresSafeArea(.keyboard)
    }

    private func closeDisableProPopup() { withAnimation { showDisableProPopup = false }; disableProPassword = ""; disableProErrorMessage = nil }
    private func verifyAndDisablePro() {
        guard let currentUser = viewModel.currentUser else { return }
        if disableProPassword == currentUser.password {
            withAnimation(.spring(response: 0.3)) { isProfessional = false }
            closeDisableProPopup()
        } else {
            withAnimation { disableProErrorMessage = "Password yang kamu masukkan salah." }
        }
    }
}

// Tambahan komponen Card UI Helper
struct DSCard<Content: View>: View {
    var content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content.background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(DS.border, lineWidth: 1))
            .shadow(color: DS.indigo.opacity(0.06), radius: 10, x: 0, y: 3).shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
}
struct DSSectionHeader: View {
    let title: String
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2).fill(DS.brandGradient).frame(width: 3, height: 16)
            Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(DS.textSecondary).textCase(.uppercase).tracking(0.6)
        }
    }
}
struct DSBadge: View {
    let label: String
    let color: Color
    var body: some View {
        Text(label).font(.system(size: 10, weight: .bold)).foregroundColor(color).padding(.horizontal, 7).padding(.vertical, 3).background(color.opacity(0.13)).clipShape(Capsule())
    }
}
