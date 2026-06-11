//
//  JoinEventView.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 28/04/26.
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
    static let brandGradientSubtle = LinearGradient(
        colors: [indigoDark.opacity(0.85), purple.opacity(0.75)], startPoint: .leading, endPoint: .trailing)
}

struct JoinEventView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var code = ""
    @State private var showAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bgPrimary.ignoresSafeArea()

                VStack(spacing: 32) {
                    Spacer()

                    // ── Icon
                    ZStack {
                        Circle()
                            .fill(DS.indigoMuted)
                            .frame(width: 80, height: 80)
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(DS.brandGradient)
                    }

                    // ── Heading
                    VStack(spacing: 8) {
                        Text("Gabung Kepanitiaan")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(DS.textPrimary)
                        Text("Masukkan 6-digit kode yang diberikan oleh koordinator kepanitiaan Anda.")
                            .font(.system(size: 14))
                            .foregroundColor(DS.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }

                    // ── Code input
                    DSCard {
                        VStack(spacing: 14) {
                            Text("Kode Bergabung")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(DS.textSecondary)
                                .textCase(.uppercase)
                                .tracking(0.5)

                            TextField("Contoh: ABC123", text: $code)
                                .font(.system(size: 26, weight: .bold, design: .monospaced))
                                .foregroundColor(DS.indigo)
                                .multilineTextAlignment(.center)
                                .tracking(4)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(DS.bgElevated)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(code.isEmpty ? DS.border : DS.indigo.opacity(0.35), lineWidth: 1.5)
                                )
                        }
                        .padding(20)
                    }
                    .padding(.horizontal, 24)

                    // ── Join button
                    DSPrimaryButton(label: "Bergabung Sekarang", icon: "arrow.right.circle.fill") {
                        if viewModel.joinEvent(code: code) {
                            dismiss()
                        } else {
                            showAlert = true
                        }
                    }
                    .opacity(code.isEmpty ? 0.45 : 1.0)
                    .disabled(code.isEmpty)
                    .padding(.horizontal, 24)

                    Spacer()
                    Spacer()
                }
                .navigationTitle("Join Event")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Batal") { dismiss() }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(DS.textSecondary)
                    }
                }
            }
        }
        .alert("Kode Tidak Ditemukan", isPresented: $showAlert) {
            Button("Coba Lagi", role: .cancel) { }
        } message: {
            Text("Kode \"\(code)\" tidak terdaftar. Pastikan kode benar dan coba lagi.")
        }
    }
}
