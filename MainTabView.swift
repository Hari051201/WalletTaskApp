//
//  MainTabView.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }

            NavigationStack {
                TransHistView()
            }
            .tabItem {
                Label("History", systemImage: "list.bullet")
            }

            NavigationStack {
                AddCardView()
            }
            .tabItem {
                Label("My Cards", systemImage: "creditcard.fill")
            }
        }
    }
}


#Preview {
    MainTabView()
}
