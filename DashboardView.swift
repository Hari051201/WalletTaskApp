//
//  HomeView.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var walletVM = WalletViewModel()
    @State private var showAddWallet = false
    @State private var showQR = false
    
    var body: some View {
        TabView {
            NavigationStack {
                VStack(spacing: 16) {
                    HStack {
                        Button(action: {}) { Image(systemName: "chevron.left") }
                        Spacer()
                        Button { showQR = true } label: { Image(systemName: "gearshape") }
                    }
                    .padding(.horizontal)
                    
                    BalanceCard(balance: walletVM.totalBalance)
                    
                    List(walletVM.wallets) { wallet in
                        WalletRow(wallet: wallet)
                    }
                    .listStyle(.plain)
                    
                    Button("ADD WALLET") { showAddWallet = true }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(30)
                        .padding(.horizontal)
                }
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
        .onAppear {
            walletVM.fetchWallets()
        }
        .sheet(isPresented: $showAddWallet) {
            AddWalletView(walletVM: walletVM)
        }
        .sheet(isPresented: $showQR) {
            QRCodeView()
        }
    }
}

struct BalanceCard: View {
    let balance: Double
    
    var body: some View {
        VStack {
            Text("My Balance")
                .foregroundColor(.white)
            
            Text("$\(balance, specifier: "%.2f")")
                .font(.largeTitle)
                .bold()
            
            Text("TOTAL BALANCE")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(colors: [.purple, .blue],
                           startPoint: .leading,
                           endPoint: .trailing)
        )
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

struct AddWalletView: View {
    
    @Environment(\.dismiss) var dismiss
    @ObservedObject var walletVM: WalletViewModel
    
    @State private var method = "Money Cash"
    @State private var description = ""
    @State private var amount = ""
    
    let methods = ["Money Cash", "Debit Card", "Bank Account", "Credit Card"]
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text("Add Wallet")
                .font(.title2)
                .bold()
            
            Picker("Method", selection: $method) {
                ForEach(methods, id: \.self) {
                    Text($0)
                }
            }
            .pickerStyle(.menu)
            
            TextField("Description", text: $description)
                .textFieldStyle(.roundedBorder)
            
            TextField("Amount", text: $amount)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
            
            Button("Submit") {
                if let value = Double(amount) {
                    walletVM.addWallet(
                        method: method,
                        description: description,
                        amount: value
                    )
                    dismiss()
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .padding()
    }
}



struct WalletRow: View {
    
    let wallet: Wallet
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName(for: wallet.method))
                .font(.title3)
                .frame(width: 40, height: 40)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(wallet.method)
                    .font(.headline)
                
                Text(wallet.description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(amountText)
                .font(.headline)
                .foregroundColor(wallet.amount < 0 ? .red : .green)
        }
        .padding(.vertical, 6)
    }
    
    // MARK: - Helpers
    
    private var amountText: String {
        let sign = wallet.amount < 0 ? "-" : "+"
        return "\(sign)$\(abs(wallet.amount), default: "%.2f")"
    }
    
    private func iconName(for method: String) -> String {
        switch method {
        case "Money Cash":
            return "banknote"
        case "Debit Card":
            return "creditcard"
        case "Bank Account":
            return "building.columns"
        case "Credit Card":
            return "creditcard.fill"
        default:
            return "wallet.pass"
        }
    }
}




#Preview {
    DashboardView()
}
