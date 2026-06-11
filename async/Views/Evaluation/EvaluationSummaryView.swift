//
//  EvaluationSummaryView.swift
//  async
//
//  Created by Vanness Aurelius Gunawan on 29/04/26.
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


struct EvaluationSummaryView: View {
    @EnvironmentObject var viewModel: AppViewModel

    var body: some View {
        let eventEvals   = viewModel.evaluations.filter { $0.eventId == viewModel.activeEvent?.id }
        let totalRating  = eventEvals.reduce(0) { $0 + $1.rating }
        let avgRating    = eventEvals.isEmpty ? 0.0 : Double(totalRating) / Double(eventEvals.count)
        let ownerData    = eventEvals.first(where: { $0.vendors != nil || $0.sponsors != nil })

        NavigationStack {
            ZStack {
                DS.bgPrimary.ignoresSafeArea()

                if eventEvals.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "chart.bar")
                            .font(.system(size: 36))
                            .foregroundColor(DS.textTertiary)
                        Text("Belum ada evaluasi yang dikumpulkan.")
                            .font(.system(size: 14))
                            .foregroundColor(DS.textSecondary)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {

                            // ── Average score hero
                            DSCard {
                                VStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .trim(from: 0, to: CGFloat(avgRating / 5.0))
                                            .stroke(DS.brandGradient,
                                                    style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                            .rotationEffect(.degrees(-90))
                                            .frame(width: 110, height: 110)

                                        Circle()
                                            .stroke(DS.bgElevated, lineWidth: 12)
                                            .frame(width: 110, height: 110)

                                        VStack(spacing: 2) {
                                            Text(String(format: "%.1f", avgRating))
                                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                                .foregroundStyle(DS.brandGradient)
                                            Text("/ 5.0")
                                                .font(.system(size: 12))
                                                .foregroundColor(DS.textTertiary)
                                        }
                                    }

                                    HStack(spacing: 6) {
                                        ForEach(1...5, id: \.self) { i in
                                            Image(systemName: i <= Int(round(avgRating)) ? "star.fill" : "star")
                                                .font(.system(size: 18))
                                                .foregroundColor(i <= Int(round(avgRating)) ? DS.warning : DS.border)
                                        }
                                    }

                                    Text("\(eventEvals.count) Responden")
                                        .font(.system(size: 13))
                                        .foregroundColor(DS.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                            }

                            // ── External parties
                            if ownerData?.sponsors != nil || ownerData?.vendors != nil {
                                VStack(spacing: 12) {
                                    DSSectionHeader(title: "Arsip Pihak Eksternal")
                                        .frame(maxWidth: .infinity, alignment: .leading)

                                    if let vendors = ownerData?.vendors {
                                        externalCard(icon: "shippingbox.fill", title: "Vendor", body: vendors)
                                    }
                                    if let sponsors = ownerData?.sponsors {
                                        externalCard(icon: "star.fill", title: "Sponsor", body: sponsors)
                                    }
                                }
                            }

                            // ── Feedback list
                            let withFeedback = eventEvals.filter { !$0.feedback.isEmpty }
                            if !withFeedback.isEmpty {
                                VStack(spacing: 12) {
                                    HStack {
                                        DSSectionHeader(title: "Kritik & Saran")
                                        Spacer()
                                        DSBadge(label: "\(withFeedback.count)", color: DS.indigo)
                                    }

                                    VStack(spacing: 8) {
                                        ForEach(withFeedback) { eval in
                                            DSCard {
                                                VStack(alignment: .leading, spacing: 10) {
                                                    HStack(spacing: 8) {
                                                        ZStack {
                                                            Circle().fill(DS.indigoMuted).frame(width: 34, height: 34)
                                                            Text(String((viewModel.getUser(byId: eval.userId)?.name ?? "A").prefix(1)).uppercased())
                                                                .font(.system(size: 13, weight: .bold))
                                                                .foregroundStyle(DS.brandGradient)
                                                        }
                                                        Text(viewModel.getUser(byId: eval.userId)?.name ?? "Anonim")
                                                            .font(.system(size: 14, weight: .semibold))
                                                            .foregroundColor(DS.textPrimary)
                                                        Spacer()
                                                        HStack(spacing: 3) {
                                                            Text("\(eval.rating)")
                                                                .font(.system(size: 13, weight: .bold))
                                                                .foregroundColor(DS.warning)
                                                            Image(systemName: "star.fill")
                                                                .font(.system(size: 11))
                                                                .foregroundColor(DS.warning)
                                                        }
                                                    }

                                                    Text(eval.feedback)
                                                        .font(.system(size: 14))
                                                        .foregroundColor(DS.textSecondary)
                                                        .fixedSize(horizontal: false, vertical: true)
                                                }
                                                .padding(14)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Laporan Evaluasi")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func externalCard(icon: String, title: String, body: String) -> some View {
        DSCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(DS.indigoMuted)
                            .frame(width: 36, height: 36)
                        Image(systemName: icon)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(DS.brandGradient)
                    }
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(DS.textPrimary)
                }
                Text(body)
                    .font(.system(size: 13))
                    .foregroundColor(DS.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
        }
    }
}
