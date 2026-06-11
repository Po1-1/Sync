//
//  EditProfileView.swift
//  async
//

import SwiftUI

private enum DS {
    static let indigo        = Color(red: 0.29, green: 0.34, blue: 0.90)
    static let indigoMuted   = Color(red: 0.29, green: 0.34, blue: 0.90).opacity(0.12)
    static let purple        = Color(red: 0.58, green: 0.28, blue: 0.90)
    static let bgPrimary     = Color(UIColor { t in t.userInterfaceStyle == .dark
        ? UIColor(red: 0.09, green: 0.09, blue: 0.12, alpha: 1)
        : UIColor(red: 0.97, green: 0.97, blue: 0.99, alpha: 1)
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

struct EditProfileView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss

    @State private var name     = ""
    @State private var email    = ""
    
    // Password Logic
    @State private var oldPasswordInput = ""
    @State private var newPasswordInput = ""
    @State private var isOldPasswordVerified = false
    @State private var isPasswordVisible = false
    @State private var showVerificationError = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bgPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        // ── Avatar Preview
                        avatarHeader

                        // ── Form Fields
                        VStack(spacing: 12) {
                            DSSectionHeader(title: "Informasi Akun")
                                .frame(maxWidth: .infinity, alignment: .leading)

                            DSCard {
                                VStack(spacing: 16) {
                                    formField(icon: "person.fill", label: "Nama Lengkap", placeholder: "Nama Anda", text: $name)
                                    
                                    Divider().background(DS.border)
                                    
                                    formField(icon: "envelope.fill", label: "Email", placeholder: "email@anda.com", text: $email, isDisabled: true)
                                    
                                    Divider().background(DS.border)
                                    
                                    // ── Password Section with Verification
                                    passwordSection
                                }
                                .padding(18)
                            }
                        }

                        DSPrimaryButton(label: "Simpan Perubahan", icon: "checkmark.circle.fill") {
                            saveChanges()
                        }
                        .opacity(name.isEmpty ? 0.45 : 1.0)
                        .disabled(name.isEmpty)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
                .navigationTitle("Edit Profil")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear {
                    name  = viewModel.currentUser?.name ?? ""
                    email = viewModel.currentUser?.email ?? ""
                }
            }
        }
    }

    // MARK: - Components
    
    private var avatarHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(DS.indigoMuted).frame(width: 72, height: 72)
                    .overlay(Circle().stroke(DS.indigo.opacity(0.25), lineWidth: 2))
                Text(name.prefix(1).uppercased())
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.brandGradient)
            }
            Text("Edit foto profil segera hadir").font(.system(size: 12)).foregroundColor(DS.textTertiary)
        }
        .padding(.top, 8)
    }

    private var passwordSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !isOldPasswordVerified {
                // Step 1: Input Password Lama
                VStack(alignment: .leading, spacing: 8) {
                    labelView(icon: "lock.shield.fill", title: "Verifikasi Password Lama")
                    
                    HStack {
                        SecureField("Masukkan password saat ini", text: $oldPasswordInput)
                        
                        Button("Verifikasi") {
                            verifyOldPassword()
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(DS.indigo)
                        .disabled(oldPasswordInput.isEmpty)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    if showVerificationError {
                        Text("Password lama salah. Silakan coba lagi.")
                            .font(.system(size: 11))
                            .foregroundColor(.red)
                    }
                }
            } else {
                // Step 2: Input Password Baru (Muncul setelah verifikasi sukses)
                VStack(alignment: .leading, spacing: 8) {
                    labelView(icon: "key.fill", title: "Password Baru")
                    
                    HStack {
                        if isPasswordVisible {
                            TextField("Masukkan password baru", text: $newPasswordInput)
                        } else {
                            SecureField("Masukkan password baru", text: $newPasswordInput)
                        }
                        
                        Button(action: { isPasswordVisible.toggle() }) {
                            Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(DS.textSecondary)
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(DS.bgElevated).clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.green.opacity(0.5), lineWidth: 1))
                    
                    Text("Identitas terverifikasi. Anda bisa membuat password baru.")
                        .font(.system(size: 11))
                        .foregroundColor(.green)
                }
            }
        }
    }

    private func labelView(icon: String, title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 11, weight: .semibold)).foregroundStyle(DS.brandGradient)
            Text(title).font(.system(size: 12, weight: .semibold)).foregroundColor(DS.textSecondary).textCase(.uppercase)
        }
    }

    private func formField(icon: String, label: String, placeholder: String, text: Binding<String>, isDisabled: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            labelView(icon: icon, title: label)
            TextField(placeholder, text: text)
                .font(.system(size: 15))
                .foregroundColor(isDisabled ? DS.textTertiary : DS.textPrimary)
                .disabled(isDisabled)
                .padding(.horizontal, 14).padding(.vertical, 12)
                .background(isDisabled ? DS.bgPrimary : DS.bgElevated)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(DS.border, lineWidth: 1))
        }
    }

    // MARK: - Logic
    
    private func verifyOldPassword() {
        // Cek apakah input cocok dengan password yang ada di viewModel
        if oldPasswordInput == viewModel.currentUser?.password {
            withAnimation {
                isOldPasswordVerified = true
                showVerificationError = false
            }
        } else {
            showVerificationError = true
        }
    }

    private func saveChanges() {
        viewModel.currentUser?.name = name
        
        // Hanya update password jika sudah diverifikasi dan diisi
        if isOldPasswordVerified && !newPasswordInput.isEmpty {
            viewModel.currentUser?.password = newPasswordInput
        }
        
        dismiss()
    }
}

// MARK: - Komponen Tombol yang Hilang
struct DSPrimaryButton: View {
    let label: String
    let icon: String
    var action: () -> Void = {}
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 14, weight: .semibold))
                Text(label).font(.system(size: 15, weight: .semibold))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).opacity(0.7)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(DS.brandGradient)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: DS.indigo.opacity(0.30), radius: 8, x: 0, y: 4)
        }
    }
}
