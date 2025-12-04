//
//  EnterPhoneView.swift
//  Ping
//
//  Created by Karim Sammouri on 11/26/25.
//

import SwiftUI
import FirebaseAuth

struct EnterPhoneView: View {
    @State private var phoneNumber = ""
    @State private var country = "United States"
    @State private var countryCode = "+1"
    
    // Firebase auth
    @State private var isLoading = false
    @State private var isError = false
    @State private var errorMessage = ""
    
    // Navigation
    @State private var navigateToVerification = false
    
    // Country picker
    @State private var showPicker = false
    @State private var selectedIndex = 0
    
    @FocusState private var isPhoneFieldFocused: Bool
    
    private var formattedPhoneNumber: String {
        var formatted = phoneNumber
        if formatted.first == "0" {
            formatted.removeFirst()
        }
        return "\(countryCode)\(formatted)"
    }
    
    var body: some View {
        VStack {
            // Navigation bar
            Color.pingGreen
                .frame(height: 120)
                .overlay(
                    Text("Enter Your Phone Number")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .padding(.top, 55)
                )
                .ignoresSafeArea(edges: .top)
            
            // Phone number prompt
            Text("Ping will need to verify your phone number.\nCarrier charges may apply.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            // Phone number input
            VStack {
                Button {
                    showPicker = true
                } label: {
                    HStack {
                        Text(country)
                        Image(systemName: "chevron.down")
                    }
                }
                
                HStack {
                    Text(countryCode)
                    
                    TextField("", text: $phoneNumber, prompt: Text("your phone number"))
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 10)
                        .focused($isPhoneFieldFocused)
                        .onChange(of: phoneNumber) { _, newValue in
                            let sanitized = sanitizePhoneNumber(newValue)
                            if sanitized != newValue {
                                phoneNumber = sanitized
                            }
                        }
                }
                .padding(10)
                
                Divider()
            }
            .padding(.horizontal, 30)
            .padding(.top, 30)
            
            // "Continue" button
            Button {
                sendVerificationCode()
            } label: {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Continue")
                }
            }
            .font(.title3)
            .padding(.top, 30)
            .disabled(phoneNumber.count < 7 || isLoading)
            
            Spacer()
        }
        .dynamicTypeSize(.xSmall ... .xxxLarge)
        .navigationBarHidden(true)
        .onAppear {
            isPhoneFieldFocused = true
        }
        .sheet(isPresented: $showPicker) {
            pickerSheet
        }
        .alert("Error", isPresented: $isError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .navigationDestination(isPresented: $navigateToVerification) {
            VerificationView()
        }
    }
    
    // MARK: - Helpers
    
    private func sanitizePhoneNumber (_ input: String) -> String {
        return input.filter { $0.isNumber }
    }
    
    @MainActor
    private func sendVerificationCode() {
        isLoading = true
        let number = formattedPhoneNumber
        
        PhoneAuthProvider.provider()
            .verifyPhoneNumber(number, uiDelegate: nil) { verificationID, error in
                isLoading = false
                if error != nil {
                    errorMessage = "Verification failed. Please try again."
                    isError = true
                    return
                }
                UserDefaults.standard.set(verificationID, forKey: "authVerificationID")
                navigateToVerification = true
            }
    }
    
    // MARK: - Picker Sheet
    
    private var pickerSheet: some View {
        VStack {
            HStack {
                Spacer()
                Button("Done") {
                    country = countries[selectedIndex].0
                    countryCode = countries[selectedIndex].1
                    showPicker = false
                }
                .padding()
            }
            
            Picker("Select Country", selection: $selectedIndex) {
                ForEach(countries.indices, id: \.self) { index in
                    Text("\(countries[index].0) \(countries[index].1)")
                }
            }
            .pickerStyle(.wheel)
        }
        .presentationDetents([.height(200)])
    }
    
    // MARK: - Tuple Array of Country Codes
    
    private let countries = [
        ("United States", "+1"),
        ("Canada", "+1"),
        ("United Kingdom", "+44"),
        ("Australia", "+61"),
        ("France", "+33"),
        ("Germany", "+49")
    ]
}

#Preview {
    EnterPhoneView()
}
