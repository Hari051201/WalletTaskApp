//
//  AuthViewModel.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import Foundation
import FirebaseAuth
import Combine

class AuthViewModel: ObservableObject {
    
    @Published var isAuthenticated = false
    @Published var errorMessage: String?
    
    func login(email: String, password: String) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            self.isAuthenticated = true
        }
    }
    
    func signup(name: String, email: String, password: String) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            
            let changeRequest = result?.user.createProfileChangeRequest()
            changeRequest?.displayName = name
            changeRequest?.commitChanges()
            
            self.isAuthenticated = true
        }
    }

    
    func logout() {
        try? Auth.auth().signOut()
        isAuthenticated = false
    }
}
