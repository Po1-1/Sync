//
//  RegisterView.swift
//  async
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var name     = ""
    @State private var email    = ""
    @State private var password = ""
    @State private var showError = false

    @Environment(\.colorScheme) var colorScheme

    private let indigo      = Color(red: 0.29, green: 0.34, blue: 0.90)
    private let purple      = Color(red: 0.58, green: 0.28, blue: 0.90)

    private var bgColors: [Color] {
        colorScheme == .dark
            ? [Color(red: 0.09, green: 0.09, blue: 0.12),
               Color(red: 0.13, green: 0.10, blue: 0.22),
               Color(red: 0.09, green: 0.09, blue: 0.12)]
            : [Color(red: 0.95, green: 0.95, blue: 0.99),
               Color(red: 0.88, green: 0.88, blue: 0.98),
               Color(red: 0.93, green: 0.90, blue: 0.99)]
    }

    private var isFormValid: Bool {
        !name.isEmpty && !email.isEmpty && !password.isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                Circle()
                    .fill(indigo.opacity(0.18))
                    .frame(width: 260, height: 260)
                    .blur(radius: 60)
                    .offset(x: -120, y: -300)

                VStack {
                    Spacer()

                    VStack(spacing: 26) {
                        VStack(spacing: 10) {
                            Text("Create Account")
                                .font(.system(size: 34, weight: .heavy, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing)
                                )

                            Text("Join your team on SynC")
                                .font(.subheadline)
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : indigo.opacity(0.65))
                        }

                        VStack(spacing: 18) {
                            inputField(title: "Full Name",  placeholder: "Enter your name",  text: $name)
                            inputField(title: "Email",      placeholder: "Enter your email", text: $email, keyboard: .emailAddress)
                            secureInputField(title: "Password", placeholder: "Enter your password", text: $password)

                            if !password.isEmpty { passwordStrengthView }
                        }

                        Button {
                            if viewModel.register(name: name, email: email, password: password) {
                                dismiss()
                            } else {
                                showError = true
                            }
                        } label: {
                            Text("Create Account")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    isFormValid
                                        ? AnyShapeStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
                                        : AnyShapeStyle(Color.gray.opacity(0.35))
                                )
                                .cornerRadius(18)
                                .shadow(color: isFormValid ? indigo.opacity(0.30) : .clear, radius: 12, y: 8)
                        }
                        .disabled(!isFormValid)

                        HStack(spacing: 4) {
                            Text("Already have an account?")
                                .foregroundColor(.secondary)
                            Button("Login") { dismiss() }
                                .fontWeight(.bold)
                                .foregroundStyle(LinearGradient(colors: [indigo, purple], startPoint: .leading, endPoint: .trailing))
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
            .alert("Registration Failed", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Email already in use.")
            }
        }
    }

    // ... (Fungsi helper inputField, secureInputField, dan passwordStrengthView tetap sama)
    // Pastikan background di dalam inputField juga disesuaikan agar tidak terlalu gelap/kontras.
    private func inputField(title: String, placeholder: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.footnote).foregroundColor(.secondary)
            TextField(placeholder, text: text)
                .padding()
                .background(RoundedRectangle(cornerRadius: 16).fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.gray.opacity(0.05)))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(indigo.opacity(0.1), lineWidth: 1))
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
    }

    private func secureInputField(title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.footnote).foregroundColor(.secondary)
            SecureField(placeholder, text: text)
                .padding()
                .background(RoundedRectangle(cornerRadius: 16).fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.gray.opacity(0.05)))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(indigo.opacity(0.1), lineWidth: 1))
        }
    }

    private var passwordStrengthView: some View {
        let s = passwordStrength
        return HStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(Color.primary.opacity(0.08))
                    RoundedRectangle(cornerRadius: 3).fill(s.color)
                        .frame(width: geo.size.width * s.progress)
                }
            }
            .frame(height: 5)
            Text(s.label).font(.system(size: 11, weight: .semibold)).foregroundColor(s.color).frame(width: 55, alignment: .trailing)
        }
    }

    private var passwordStrength: (label: String, color: Color, progress: CGFloat) {
        let l = password.count
        if l < 6  { return ("Weak",   .red,    0.25) }
        if l < 10 { return ("Medium", .orange, 0.60) }
        return ("Strong", indigo, 1.0)
    }
}
