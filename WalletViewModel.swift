//
//  WalletViewModel.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import FirebaseFirestore
import FirebaseAuth
import Combine

class WalletViewModel: ObservableObject {
    
    @Published var wallets: [Wallet] = []
    @Published var totalBalance: Double = 0
    
    private let db = Firestore.firestore()
    
    func fetchWallets() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        db.collection("users")
            .document(uid)
            .collection("wallets")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, _ in
                
                self.wallets = snapshot?.documents.map {
                    Wallet(
                        id: $0.documentID,
                        method: $0["method"] as? String ?? "",
                        description: $0["description"] as? String ?? "",
                        amount: $0["amount"] as? Double ?? 0
                    )
                } ?? []
                
                self.totalBalance = self.wallets.reduce(0) { $0 + $1.amount }
            }
    }
    
    func addWallet(method: String, description: String, amount: Double) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let data: [String: Any] = [
            "method": method,
            "description": description,
            "amount": amount,
            "createdAt": Timestamp()
        ]
        
        db.collection("users")
            .document(uid)
            .collection("wallets")
            .addDocument(data: data)
    }
}
