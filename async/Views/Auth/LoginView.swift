//
//  LoginView.swift
//  async
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: AppViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var showingRegister = false
    @State private var showError = false

    @Environment(\.colorScheme) var colorScheme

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
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                // Decorative blobs
                Circle()
                    .fill(indigo.opacity(0.18))
                    .frame(width: 260, height: 260)
                    .blur(radius: 60)
                    .offset(x: -120, y: -300)

                Circle()
                    .fill(purple.opacity(0.14))
                    .frame(width: 260, height: 260)
                    .blur(radius: 70)
                    .offset(x: 140, y: 320)

                VStack {
                    Spacer()

                    // White Glass Card
                    VStack(spacing: 28) {
                        // Branding
                        VStack(spacing: 10) {
                            Text("SynC")
                                .font(.system(size: 48, weight: .heavy, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [indigo, purple],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )

                            Text("Synchronize your team")
                                .font(.subheadline)
                                .foregroundColor(
                                    colorScheme == .dark
                                        ? Color.white.opacity(0.6)
                                        : indigo.opacity(0.65)
                                )
                        }

                        // Input fields
                        VStack(spacing: 18) {
                            inputSection(title: "Email", placeholder: "Enter your email", text: $email, isSecure: false)
                            inputSection(title: "Password", placeholder: "Enter your password", text: $password, isSecure: true)
                        }

                        // Login button
                        Button(action: {
                            if !viewModel.login(email: email, password: password) {
                                showError = true
                            }
                        }) {
                            Text("Login")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(18)
                                .shadow(color: indigo.opacity(0.30), radius: 12, y: 8)
                        }

                        // Register link
                        HStack(spacing: 4) {
                            Text("Don't have an account?")
                                .foregroundColor(.secondary)

                            Button(action: { showingRegister = true }) {
                                Text("Register")
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)
                                    )
                            }
                        }
                        .font(.footnote)
                    }
                    .padding(28)
                    .background(
                        RoundedRectangle(cornerRadius: 35)
                            .fill(colorScheme == .dark ? Color(red: 0.15, green: 0.15, blue: 0.20) : Color.white)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 35)
                            .stroke(colorScheme == .dark ? Color.white.opacity(0.1) : indigo.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.08), radius: 20, x: 0, y: 10)
                    .padding(.horizontal, 24)

                    Spacer()
                }
            }
            .sheet(isPresented: $showingRegister) { RegisterView() }
            .alert("Login Failed", isPresented: $showError) {
                Button("Retry", role: .cancel) { }
            } message: {
                Text("Invalid email or password.")
            }
        }
    }

    @ViewBuilder
    private func inputSection(title: String, placeholder: String, text: Binding<String>, isSecure: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote)
                .foregroundColor(.secondary)
            
            Group {
                if isSecure {
                    SecureField(placeholder, text: text)
                } else {
                    TextField(placeholder, text: text)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.gray.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(indigo.opacity(0.1), lineWidth: 1)
            )
            .autocapitalization(.none)
        }
    }
}
