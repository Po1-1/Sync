//
//  EditEventView.swift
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
    static let warning       = Color(red: 0.97, green: 0.56, blue: 0.18)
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

struct EditEventView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    var event: Event
    
    @State private var eventName: String
    @State private var isProfessional: Bool
    
    @State private var showMidtrans     = false
    @State private var snapToken        = ""
    @State private var isLoadingPayment = false
    @State private var copiedCode       = false

    @State private var showDisableProPopup    = false
    @State private var disableProPassword     = ""
    @State private var disableProErrorMessage: String? = nil

    @State private var hasInitialized = false

    init(event: Event) {
        self.event = event
        self._eventName = State(initialValue: event.name)
        self._isProfessional = State(initialValue: event.isProfessional)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {

                        // ── Event name
                        VStack(spacing: 12) {
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 2).fill(DS.indigo).frame(width: 3, height: 16)
                                Text("Detail Event").font(.system(size: 13, weight: .semibold)).foregroundColor(DS.textSecondary).textCase(.uppercase).tracking(0.6)
                            }.frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 10) {
                                Text("Nama Event")
                                    .font(.system(size: 12, weight: .semibold)).foregroundColor(DS.textSecondary).textCase(.uppercase).tracking(0.5)

                                TextField("Nama Event", text: $eventName)
                                    .font(.system(size: 15)).foregroundColor(DS.textPrimary)
                                    .padding(.horizontal, 14).padding(.vertical, 12)
                                    .background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(DS.border, lineWidth: 1))
                            }
                            .padding(18).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(DS.border, lineWidth: 1))
                        }

                        // ── Join Code
                        VStack(spacing: 12) {
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 2).fill(DS.indigo).frame(width: 3, height: 16)
                                Text("Join Code").font(.system(size: 13, weight: .semibold)).foregroundColor(DS.textSecondary).textCase(.uppercase).tracking(0.6)
                            }.frame(maxWidth: .infinity, alignment: .leading)

                            Button(action: {
                                UIPasteboard.general.string = event.joinCode
                                withAnimation(.spring(response: 0.3)) { copiedCode = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { withAnimation { copiedCode = false } }
                            }) {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous).fill(DS.indigoMuted).frame(width: 38, height: 38)
                                        Image(systemName: copiedCode ? "checkmark.circle.fill" : "doc.on.doc.fill").font(.system(size: 15, weight: .semibold)).foregroundColor(copiedCode ? DS.success : DS.indigo)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Kode Bergabung").font(.system(size: 12)).foregroundColor(DS.textSecondary)
                                        Text(event.joinCode).font(.system(size: 18, weight: .bold, design: .monospaced)).foregroundColor(DS.indigo).tracking(2)
                                    }
                                    Spacer()
                                    if copiedCode { Text("Tersalin!").font(.system(size: 12, weight: .semibold)).foregroundColor(DS.success).transition(.scale.combined(with: .opacity)) }
                                }
                                .padding(16).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(DS.border, lineWidth: 1))
                            }
                            .buttonStyle(PlainButtonStyle())
                        }

                        // ── Plan
                        VStack(spacing: 12) {
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 2).fill(DS.indigo).frame(width: 3, height: 16)
                                Text("Paket Langganan").font(.system(size: 13, weight: .semibold)).foregroundColor(DS.textSecondary).textCase(.uppercase).tracking(0.6)
                            }.frame(maxWidth: .infinity, alignment: .leading)

                            togglePlanCard()

                            Text("Menonaktifkan Professional Plan akan menyembunyikan Progress Bar real-time di Dashboard.")
                                .font(.system(size: 12)).foregroundColor(DS.textTertiary).padding(.horizontal, 4)
                        }

                        // ── Save Button
                        Button(action: {
                            viewModel.updateEvent(eventId: event.id, newName: eventName, isProfessional: isProfessional)
                            dismiss()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill").font(.system(size: 16, weight: .semibold))
                                Text("Simpan Perubahan").font(.system(size: 15, weight: .bold))
                            }
                            .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(LinearGradient(colors: [DS.indigo, DS.purple], startPoint: .leading, endPoint: .trailing))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .shadow(color: DS.indigo.opacity(0.35), radius: 6, y: 3)
                        }
                        .opacity(eventName.isEmpty ? 0.45 : 1.0)
                        .disabled(eventName.isEmpty)
                    }
                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 40)
                }
                .navigationTitle("Edit Event")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear {
                    if !hasInitialized {
                        eventName      = event.name
                        isProfessional = event.isProfessional
                        hasInitialized = true
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Batal") { dismiss() }.font(.system(size: 15, weight: .medium)).foregroundColor(DS.textSecondary)
                    }
                }

                if showDisableProPopup { disableProOverlay() }
            }
        }
        .sheet(isPresented: $showMidtrans) {
            MidtransPaymentView(snapToken: snapToken, isProfessional: $isProfessional, onPaymentSuccess: {
                // Update langsung ke ViewModel agar status PRO tetap terjaga
                isProfessional = true
                viewModel.updateEvent(eventId: event.id, newName: eventName, isProfessional: true)
                showMidtrans = false
            })
        }
    }

    @ViewBuilder
    private func togglePlanCard() -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(DS.purpleMuted).frame(width: 42, height: 42)
                if isLoadingPayment {
                    ProgressView().tint(DS.purple).scaleEffect(0.8)
                } else {
                    Image(systemName: isProfessional ? "star.fill" : "star").font(.system(size: 18, weight: .semibold)).foregroundColor(DS.purple)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("Professional Plan").font(.system(size: 15, weight: .semibold)).foregroundColor(DS.textPrimary)
                    if isProfessional { Text("PRO").font(.system(size: 10, weight: .bold)).foregroundColor(DS.purple).padding(.horizontal, 7).padding(.vertical, 3).background(DS.purple.opacity(0.13)).clipShape(Capsule()) }
                }
                Text("Progress tracker real-time + auto-reminder").font(.system(size: 12)).foregroundColor(DS.textSecondary)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { isProfessional },
                set: { newValue in
                    if newValue && !isProfessional {
                        isLoadingPayment = true
                        MidtransService.shared.fetchToken(amount: 50000) { token in
                            DispatchQueue.main.async {
                                isLoadingPayment = false
                                if let token = token { snapToken = token; showMidtrans = true }
                            }
                        }
                    } else if !newValue && isProfessional {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { showDisableProPopup = true }
                    }
                }
            )).tint(DS.purple).labelsHidden()
        }
        .padding(16).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(DS.border, lineWidth: 1))
    }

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
                    Text("Nonaktifkan PRO Plan?").font(.system(size: 18, weight: .bold)).foregroundColor(DS.purple).multilineTextAlignment(.center)
                    VStack(spacing: 6) {
                        Text("Progress tracker real-time dan fitur PRO lainnya akan dinonaktifkan.").font(.system(size: 13)).foregroundColor(DS.textSecondary).multilineTextAlignment(.center)
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 12)).foregroundColor(DS.warning).padding(.top, 1)
                            Text("Jika kamu menonaktifkan PRO Plan, kamu perlu **membayar ulang** untuk mengaktifkan kembali fitur PRO.").font(.system(size: 12)).foregroundColor(DS.warning).multilineTextAlignment(.leading)
                        }.padding(.horizontal, 14).padding(.vertical, 10).background(DS.warning.opacity(0.10)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(DS.warning.opacity(0.30), lineWidth: 1))
                    }
                }
                if let errorMessage = disableProErrorMessage {
                    HStack(spacing: 8) { Image(systemName: "exclamationmark.circle.fill").foregroundColor(DS.danger).font(.system(size: 13)); Text(errorMessage).font(.system(size: 13)).foregroundColor(DS.danger) }.padding(.horizontal, 14).padding(.vertical, 10).background(DS.danger.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                HStack(spacing: 10) { Image(systemName: "lock.fill").foregroundColor(DS.textTertiary).font(.system(size: 14)); SecureField("Masukkan password akun kamu", text: $disableProPassword).font(.system(size: 15)) }.padding(.horizontal, 16).padding(.vertical, 14).background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(DS.border, lineWidth: 1))
                HStack(spacing: 12) {
                    Button("Batal") { closeDisableProPopup() }.font(.system(size: 15, weight: .semibold)).foregroundColor(DS.textSecondary).frame(maxWidth: .infinity).padding(.vertical, 14).background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button("Nonaktifkan") { verifyAndDisablePro() }.font(.system(size: 15, weight: .bold)).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14).background(LinearGradient(colors: [DS.purple, Color(red: 0.42, green: 0.18, blue: 0.72)], startPoint: .leading, endPoint: .trailing)).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).shadow(color: DS.purple.opacity(0.35), radius: 6, y: 3)
                }
            }
            .padding(24).background(DS.bgSurface).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)).overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(DS.border, lineWidth: 1)).shadow(color: Color.black.opacity(0.20), radius: 30, y: 10).padding(.horizontal, 20).padding(.bottom, 24)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity)).animation(.spring(response: 0.4, dampingFraction: 0.8), value: showDisableProPopup).ignoresSafeArea(.keyboard)
    }

    private func closeDisableProPopup() { withAnimation { showDisableProPopup = false }; disableProPassword = ""; disableProErrorMessage = nil }
    private func verifyAndDisablePro() { guard let currentUser = viewModel.currentUser else { return }; if disableProPassword == currentUser.password { withAnimation(.spring(response: 0.3)) { isProfessional = false }; closeDisableProPopup() } else { withAnimation { disableProErrorMessage = "Password yang kamu masukkan salah." } } }
}
