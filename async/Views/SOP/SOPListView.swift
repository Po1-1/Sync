
//
//  SOPListView.swift
//  async
//
//  Updated — Indigo/Purple DS palette (matches DashboardView)
//

import SwiftUI

private enum SOPPal {
    static let indigo      = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoLight = Color(red: 0.44, green: 0.49, blue: 0.97)
    static let indigoMuted = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.10)
    static let purple      = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let border      = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(white: 1, alpha: 0.07) : UIColor(white: 0, alpha: 0.07)
    })

    static let brandGradient = LinearGradient(
        colors: [indigo, purple], startPoint: .leading, endPoint: .trailing
    )
}

struct SOPListView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showingAddSOP = false

    var body: some View {
        List {
            let eventSOPs = viewModel.sops.filter { $0.eventId == viewModel.activeEvent?.id }

            if eventSOPs.isEmpty {
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(SOPPal.indigoMuted)
                            .frame(width: 56, height: 56)
                        Image(systemName: "doc.text")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(SOPPal.brandGradient)
                    }
                    Text("Belum ada SOP.")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .listRowBackground(Color.clear)
            } else {
                ForEach(eventSOPs) { sop in
                    NavigationLink(destination: SOPDetailView(sop: sop)) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(SOPPal.indigoMuted)
                                    .frame(width: 38, height: 38)
                                Image(systemName: "doc.text.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(SOPPal.brandGradient)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(sop.title)
                                    .font(.system(size: 15, weight: .semibold))
                                Text(sop.description)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("SOP & Onboarding")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if (viewModel.currentUserRole == .owner || viewModel.currentUserRole == .coordinator)
                    && !(viewModel.activeEvent?.isEnded ?? false) {
                    Button(action: { showingAddSOP = true }) {
                        ZStack {
                            Circle()
                                .fill(SOPPal.indigoMuted)
                                .frame(width: 30, height: 30)
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(SOPPal.brandGradient)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddSOP) { AddSOPView() }
    }
}
