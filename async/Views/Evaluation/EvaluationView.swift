//
//  EvaluationView.swift
//  async
//
//  Redesigned — Indigo/Purple DS palette (matches DashboardView)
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


struct EvaluationView: View {
    @EnvironmentObject var viewModel: AppViewModel

    @State private var feedback     = ""
    @State private var rating       = 5
    @State private var vendorList   = ""
    @State private var sponsorList  = ""
    @State private var submitted    = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bgPrimary.ignoresSafeArea()

                if submitted {
                    // ── Success state
                    VStack(spacing: 24) {
                        Spacer()
                        ZStack {
                            Circle()
                                .fill(DS.successMuted)
                                .frame(width: 100, height: 100)
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 44, weight: .bold))
                                .foregroundColor(DS.success)
                        }
                        VStack(spacing: 10) {
                            Text("Terima Kasih! 🎉")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(DS.textPrimary)
                            Text("Evaluasi Anda berhasil dikirim. Masukan Anda sangat berharga untuk kepanitiaan selanjutnya.")
                                .font(.system(size: 14))
                                .foregroundColor(DS.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                        Spacer()
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {

                            // ── Rating
                            VStack(spacing: 12) {
                                DSSectionHeader(title: "Penilaian Event")
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                DSCard {
                                    VStack(spacing: 16) {
                                        Text("Seberapa puas Anda dengan kepanitiaan ini?")
                                            .font(.system(size: 14))
                                            .foregroundColor(DS.textSecondary)
                                            .multilineTextAlignment(.center)

                                        HStack(spacing: 12) {
                                            ForEach(1...5, id: \.self) { index in
                                                Button(action: {
                                                    withAnimation(.spring(response: 0.25)) { rating = index }
                                                }) {
                                                    Image(systemName: index <= rating ? "star.fill" : "star")
                                                        .font(.system(size: 28))
                                                        .foregroundColor(index <= rating ? DS.warning : DS.border)
                                                        .scaleEffect(index == rating ? 1.15 : 1.0)
                                                        .animation(.spring(response: 0.2), value: rating)
                                                }
                                            }
                                        }

                                        Text(ratingLabel(rating))
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(DS.warning)
                                    }
                                    .padding(20)
                                    .frame(maxWidth: .infinity)
                                }
                            }

                            // ── Feedback
                            VStack(spacing: 12) {
                                DSSectionHeader(title: "Kritik & Saran")
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                DSCard {
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text("Apa yang perlu ditingkatkan?")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundColor(DS.textSecondary)
                                            .textCase(.uppercase)
                                            .tracking(0.5)

                                        ZStack(alignment: .topLeading) {
                                            TextEditor(text: $feedback)
                                                .font(.system(size: 15))
                                                .foregroundColor(DS.textPrimary)
                                                .frame(minHeight: 120)
                                                .scrollContentBackground(.hidden)
                                                .background(Color.clear)

                                            if feedback.isEmpty {
                                                Text("Tuliskan masukan Anda di sini...")
                                                    .font(.system(size: 15))
                                                    .foregroundColor(DS.textTertiary)
                                                    .padding(.top, 8)
                                                    .padding(.leading, 4)
                                                    .allowsHitTesting(false)
                                            }
                                        }
                                        .padding(12)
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

                            // ── Owner-only sections
                            if viewModel.currentUserRole == .owner {
                                ownerSection(
                                    title: "Daftar Vendor",
                                    icon: "shippingbox.fill",
                                    placeholder: "1. Vendor Tenda - Rp ...\n2. Konsumsi - ...",
                                    footer: "Catat semua vendor pendukung acara sebagai arsip.",
                                    text: $vendorList
                                )

                                ownerSection(
                                    title: "Daftar Sponsor",
                                    icon: "star.fill",
                                    placeholder: "Contoh: PT. ABC, Toko XYZ",
                                    footer: "Catat pihak sponsor yang terlibat.",
                                    text: $sponsorList
                                )
                            }

                            // ── Submit
                            Button(action: {
                                let isOwner = viewModel.currentUserRole == .owner
                                let newEval = Evaluation(
                                    eventId: viewModel.activeEvent!.id,
                                    userId:  viewModel.currentUser!.id,
                                    rating:  rating,
                                    feedback: feedback,
                                    vendors:  isOwner && !vendorList.isEmpty  ? vendorList  : nil,
                                    sponsors: isOwner && !sponsorList.isEmpty ? sponsorList : nil
                                )
                                viewModel.evaluations.append(newEval)
                                withAnimation(.spring()) { submitted = true }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "paperplane.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                    Text("Kirim Evaluasi")
                                        .font(.system(size: 15, weight: .semibold))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .bold))
                                        .opacity(0.7)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 14)
                                .background(
                                    LinearGradient(colors: [DS.warning, Color(red: 0.97, green: 0.42, blue: 0.15)],
                                                   startPoint: .leading, endPoint: .trailing)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .shadow(color: DS.warning.opacity(0.30), radius: 8, x: 0, y: 4)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Evaluasi Akhir")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func ratingLabel(_ r: Int) -> String {
        switch r {
        case 1: return "Sangat Buruk"
        case 2: return "Buruk"
        case 3: return "Cukup"
        case 4: return "Baik"
        default: return "Sangat Baik"
        }
    }

    @ViewBuilder
    private func ownerSection(title: String, icon: String, placeholder: String, footer: String, text: Binding<String>) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(DS.brandGradient)
                DSSectionHeader(title: title)
                DSBadge(label: "OWNER", color: DS.purple)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            DSCard {
                VStack(alignment: .leading, spacing: 10) {
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: text)
                            .font(.system(size: 15))
                            .foregroundColor(DS.textPrimary)
                            .frame(minHeight: 100)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)

                        if text.wrappedValue.isEmpty {
                            Text(placeholder)
                                .font(.system(size: 15))
                                .foregroundColor(DS.textTertiary)
                                .padding(.top, 8)
                                .padding(.leading, 4)
                                .allowsHitTesting(false)
                        }
                    }
                    .padding(12)
                    .background(DS.bgElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(DS.border, lineWidth: 1)
                    )

                    Text(footer)
                        .font(.system(size: 12))
                        .foregroundColor(DS.textTertiary)
                }
                .padding(18)
            }
        }
    }
}

