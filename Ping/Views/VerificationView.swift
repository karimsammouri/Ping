//
//  VerificationView.swift
//  Ping
//
//  Created by Karim Sammouri on 11/26/25.
//

import SwiftUI
import FirebaseAuth

struct VerificationView: View {
    @State private var code = ""
    
    // Firebase auth
    @State private var isLoading = false
    @State private var isError = false
    @State private var errorMessage = ""
    
    // Navigation
    @Environment(\.dismiss) private var dismiss
    @State private var navigateToHome = false
    
    @FocusState private var isCodeFieldFocused: Bool
    
    var body: some View {
        VStack {
            // Navigation bar
            Color.pingGreen
                .frame(height: 120)
                .overlay(
                    ZStack {
                        Text("Number Verification")
                            .font(.title2)
                            .foregroundStyle(.white)
                        
                        HStack {
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.title3)
                                    .bold()
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 20)
                            }
                            .disabled(isLoading)
                            .opacity(isLoading ? 0.4 : 1)
                            
                            Spacer()
                        }
                    }
                    .padding(.top, 55)
                )
                .ignoresSafeArea(edges: .top)
            
            // Verification code prompt
            Text("Enter the 6-digit code we sent to the phone number you entered.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            // Verification code input
            VStack {
                TextField("", text: $code, prompt: Text("– – – – – –"))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.title)
                    .foregroundStyle(isError ? .red : .primary)
                    .padding(10)
                    .disabled(isLoading)
                    .focused($isCodeFieldFocused)
                    .onChange(of: code) { _, newValue in
                        let sanitized = sanitizeCode(newValue)
                        if sanitized != newValue {
                            code = sanitized
                            return
                        }
                        if sanitized.count == 6 {
                            verifyCode()
                        } else {
                            isError = false
                        }
                    }
                
                Divider()
                
                if isError {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                        .padding(.top, 10)
                }
                
                if isLoading {
                    ProgressView()
                        .font(.title3)
                        .padding(.top, 30)
                }
            }
            .padding(.horizontal, 30)
            .padding(.top, 30)
            
            Spacer()
        }
        .dynamicTypeSize(.xSmall ... .xxxLarge)
        .navigationBarHidden(true)
        .onAppear() {
            isCodeFieldFocused = true
        }
        .navigationDestination(isPresented: $navigateToHome) {
            HomeView()
        }
    }
    
    // MARK: - Helpers
    
    private func sanitizeCode(_ input: String) -> String {
        let digits = input.filter { $0.isNumber }
        return String(digits.prefix(6))
    }
    
    @MainActor
    private func verifyCode() {
        guard !isLoading else { return }
        isLoading = true
        isError = false
        
        guard let verificationID = UserDefaults.standard.string(forKey: "authVerificationID") else {
            isLoading = false
            isError = true
            errorMessage = "Verification failed. Please try again."
            return
        }
        
        let credential = PhoneAuthProvider.provider()
            .credential(withVerificationID: verificationID, verificationCode: code)
        
        Auth.auth().signIn(with: credential) { authResult, error in
            isLoading = false
            
            if error != nil {
                isError = true
                errorMessage = "Verification failed. Please try again."
                return
            }
            
            navigateToHome = true
        }
    }
}

#Preview {
    VerificationView()
}
