//
//  WalletModel.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import Foundation
import SwiftUI

// Wallet Model
struct Wallet: Identifiable {
    let id: String
    let method: String
    let description: String
    let amount: Double
}


enum TransactionType: String {
    case income
    case expense

    var title: String {
        rawValue.capitalized
    }

    var color: Color {
        self == .income ? .green : .red
    }

    var sign: String {
        self == .income ? "+" : "-"
    }
}


struct Transaction: Identifiable {
    let id: String
    let amount: Double
    let type: TransactionType
    let category: String
    let description: String
    let date: Date
}


struct CardModel: Identifiable {
    let id: String
    let holderName: String
    let cardNumber: String
    let expiry: String
    let brand: String
}



