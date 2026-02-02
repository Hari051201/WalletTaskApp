//
//  LoginView.swift
//  WalletTask
//
//  Created by M PRASHANTH on 30/01/26.
//

import SwiftUI


struct LoginView: View {

    @State private var email = ""
    @State private var password = ""
    @State private var goToHome = false
    @StateObject var authVM = AuthViewModel()
    @EnvironmentObject var authVM1: AuthViewModel
    var body: some View {
        NavigationStack {   
            VStack(spacing: 20) {

                Text("Login")
                    .font(.largeTitle)
                    .bold()

                TextField("Email", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)

                SecureField("Password", text: $password)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)

            
                Button("Login") {
                    if email.isEmpty || password.isEmpty {
                        authVM.errorMessage = "Please enter both email and password."
                    } else {
                        authVM.login(email: email, password: password)
                        goToHome = true
                    }
                   
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)

                HStack {
                    Text("Don’t have an account?")

                    NavigationLink("Sign Up") {
                        SignupView()
                    }
                    .fontWeight(.semibold)
                }

                if let error = authVM.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                }
            }
            .padding()
            .navigationDestination(isPresented: $goToHome) {
                DashboardView()
            }
        }
    }
}




struct SignupView: View {

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    
    @State private var goToLogin = false
    
    @StateObject var authVM = AuthViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("Sign Up")
                .font(.largeTitle)
                .bold()
            
            TextField("Full Name", text: $name)
                .textInputAutocapitalization(.words)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            TextField("Email", text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            SecureField("Password", text: $password)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            Button("Create Account") {
                authVM.signup(
                    name: name,
                    email: email,
                    password: password
                )
                
                goToLogin = true
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            HStack {
                Text("Already have an account?")
                NavigationLink("Login") {
                    LoginView()
                }
                .fontWeight(.semibold)
            }
            .padding(.top, 10)
            
            if let error = authVM.errorMessage {
                Text(error)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .navigationTitle("Sign Up")
        .navigationDestination(isPresented: $goToLogin) {
            LoginView()
        }
    }
}




#Preview {
    LoginView()
}
