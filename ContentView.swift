//
//  ContentView.swift
//  WalletTask
//
//  Created by M PRASHANTH on 30/01/26.
//

import SwiftUI
import SwiftData
import FirebaseAuth

struct ContentView: View {
    
    @StateObject private var authVM = AuthViewModel()
    
    var body: some View {
        NavigationStack {
            if authVM.isAuthenticated {
                DashboardView()
            } else {
                LoginView()
            }
        }
    }
}


#Preview {
    ContentView()
        
}
