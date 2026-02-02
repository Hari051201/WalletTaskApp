//
//  TransHistView.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import SwiftUI

struct TransHistView: View {

    @StateObject private var vm = TransactionViewModel()

    var body: some View {
        VStack(spacing: 16) {

            VStack(spacing: 6) {
                Text("Total Balance")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("€\(vm.totalBalance, specifier: "%.2f")")
                    .font(.largeTitle)
                    .bold()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.05), radius: 5)
            .padding(.horizontal)

            
            HStack(spacing: 12) {
                SummaryCard(
                    title: "Income",
                    amount: vm.totalIncome,
                    color: .green
                )

                SummaryCard(
                    title: "Expense",
                    amount: vm.totalSpend,
                    color: .red
                )
            }
            .padding(.horizontal)

            ScrollView {
                if vm.transactions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "tray")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)

                        Text("No transactions yet")
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 80)
                } else {
                    VStack(spacing: 20) {
                        ForEach(groupedTransactions.keys.sorted(by: >), id: \.self) { date in
                            VStack(alignment: .leading, spacing: 10) {

                                Text(formattedDate(date))
                                    .font(.caption)
                                    .foregroundColor(.gray)

                                ForEach(groupedTransactions[date] ?? []) { transaction in
                                    TransactionRow(transaction: transaction)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .onAppear {
            vm.fetchTransactions()
            vm.addTransaction(amount: 1000.00, type: .expense, paymentMode: "Salary", date: Date())
        }
    }

    private var groupedTransactions: [Date: [Transaction]] {
        Dictionary(grouping: vm.transactions) {
            Calendar.current.startOfDay(for: $0.date)
        }
    }
}


struct TransactionRow: View {

    let transaction: Transaction

    var body: some View {
        HStack {

            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.category.isEmpty ? "Transaction" : transaction.category)
                    .font(.headline)

                Text(transaction.type.title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("\(transaction.type.sign)€\(transaction.amount, specifier: "%.2f")")
                .foregroundColor(transaction.type.color)
                .fontWeight(.semibold)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}




struct SummaryCard: View {
    
    let title: String
    let amount: Double
    let color: Color
    
    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text("€\(amount, specifier: "%.2f")")
                .font(.title3)
                .bold()
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5)
    }
}

func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "MMM d"
    return formatter.string(from: date)
}




#Preview {
    TransHistView()
}
