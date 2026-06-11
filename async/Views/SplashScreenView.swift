//
//  SplashScreenView.swift
//  async
//
//  Updated — Indigo/Purple DS palette (matches DashboardView)
//

import SwiftUI

struct SplashScreenView: View {
    @State private var isActive         = false
    @State private var animate          = false

    @State private var letterOffsets: [CGFloat] = [-80, -80, -80, -80]
    @State private var letterOpacity: [Double]  = [0,   0,   0,   0  ]

    @State private var subtitleOffset:  CGFloat = 30
    @State private var subtitleOpacity: Double  = 0

    @State private var glowScale:   CGFloat = 0.85
    @State private var glowOpacity: Double  = 0

    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var viewModel: AppViewModel

    private let indigo      = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let indigoLight = Color(red: 0.44, green: 0.49, blue: 0.97)
    private let indigoDark  = Color(red: 0.20, green: 0.24, blue: 0.70)
    private let purple      = Color(red: 0.58, green: 0.28, blue: 0.90)
    private let purpleLight = Color(red: 0.72, green: 0.47, blue: 0.97)

    private var bgColors: [Color] {
        colorScheme == .dark
            ? [Color(red: 0.09, green: 0.09, blue: 0.12),
               Color(red: 0.13, green: 0.10, blue: 0.22),
               Color(red: 0.09, green: 0.09, blue: 0.12)]
            : [Color(red: 0.95, green: 0.95, blue: 0.99),
               Color(red: 0.88, green: 0.88, blue: 0.98),
               Color(red: 0.93, green: 0.90, blue: 0.99)]
    }

    var body: some View {
        if isActive {
            ContentView()
        } else {
            ZStack {
                backgroundLayer

                VStack(spacing: 18) {
                    // Logo
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [indigo.opacity(0.30), .clear],
                                    center: .center,
                                    startRadius: 10,
                                    endRadius: 70
                                )
                            )
                            .frame(width: 140, height: 140)
                            .scaleEffect(glowScale)
                            .opacity(glowOpacity)
                            .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: glowScale)

                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(
                                LinearGradient(colors: [indigo, purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 72, height: 72)
                            .shadow(color: indigo.opacity(0.35), radius: 20, y: 8)
                            .overlay(
                                Image(systemName: "person.3.fill")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                            )
                    }
                    .opacity(letterOpacity[0])

                    // Title
                    HStack(spacing: 1) {
                        ForEach(Array("SynC").enumerated().map { $0 }, id: \.offset) { index, letter in
                            Text(String(letter))
                                .font(.system(size: 54, weight: .heavy, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(colors: [indigo, purple], startPoint: .top, endPoint: .bottom)
                                )
                                .offset(y: letterOffsets[index])
                                .opacity(letterOpacity[index])
                                .scaleEffect(letterOffsets[index] == 0 ? 1 : 0.82)
                                .blur(radius: letterOffsets[index] == 0 ? 0 : 5)
                        }
                    }

                    // Subtitle
                    Text("Synchronize your team")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(
                            colorScheme == .dark
                                ? Color.white.opacity(0.6)
                                : indigo.opacity(0.65)
                        )
                        .tracking(0.4)
                        .offset(y: subtitleOffset)
                        .opacity(subtitleOpacity)
                }
            }
            .onAppear { startAnimations() }
        }
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        ZStack {
            LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            Circle()
                .fill(indigo.opacity(colorScheme == .dark ? 0.20 : 0.12))
                .frame(width: 340, height: 340)
                .blur(radius: 70)
                .offset(x: -80, y: -200)
                .scaleEffect(animate ? 1.12 : 0.92)
                .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animate)

            Circle()
                .fill(purple.opacity(colorScheme == .dark ? 0.16 : 0.10))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: 90, y: 210)
                .scaleEffect(animate ? 0.90 : 1.10)
                .animation(.easeInOut(duration: 5).repeatForever(autoreverses: true), value: animate)
        }
    }

    private func startAnimations() {
        animate.toggle()

        withAnimation(.easeInOut(duration: 1.5).delay(0.3)) {
            glowScale   = 1.15
            glowOpacity = 1
        }

        for i in 0..<letterOffsets.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.25) {
                withAnimation(.interpolatingSpring(mass: 1.2, stiffness: 120, damping: 14, initialVelocity: 0)) {
                    if i < letterOffsets.count {
                        letterOffsets[i] = 0
                        letterOpacity[i] = 1
                    }
                }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeOut(duration: 1.0)) {
                subtitleOffset  = 0
                subtitleOpacity = 1
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.3) {
            isActive = true
        }
    }
}

#Preview {
    SplashScreenView()
        .environmentObject(AppViewModel())
}
