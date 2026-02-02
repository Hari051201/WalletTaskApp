//
//  TransactionVm.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import FirebaseAuth
import FirebaseFirestore
import Combine

class TransactionViewModel: ObservableObject {

    @Published var transactions: [Transaction] = []
    @Published var totalIncome: Double = 0
    @Published var totalSpend: Double = 0
    @Published var accountBalance: Double = 0
 
    var totalBalance: Double {
        totalIncome - totalSpend
    }

    private let db = Firestore.firestore()
    private var userListener: ListenerRegistration?

    func addTransaction(amount: Double, type: TransactionType, paymentMode: String, date: Date) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let db = Firestore.firestore()
        let userRef = db.collection("users").document(uid)
        let transactionRef = userRef.collection("transactions").document()

        let transactionData: [String: Any] = [
            "amount": amount,
            "type": type.rawValue,
            "paymentMode": paymentMode,
            "transactionDate": Timestamp(date: date),
            "createdAt": Timestamp(date: Date())
        ]

        let batch = db.batch()

        batch.setData(["balance": FieldValue.increment(type == .income ? amount : -amount)], forDocument: userRef, merge: true)

        batch.setData(transactionData, forDocument: transactionRef)

        batch.commit { error in
            if let error = error {
                print("❌ Write failed: \(error.localizedDescription)")
            } else {
                print("✅ Document and Transaction created!")
            }
        }
    }
    
    func fetchTransactions() {
            guard let uid = Auth.auth().currentUser?.uid else { return }

            userListener = db.collection("users").document(uid)
                .addSnapshotListener { snapshot, error in
                    guard let data = snapshot?.data() else { return }
                    DispatchQueue.main.async {
                        self.accountBalance = data["balance"] as? Double ?? 0.0
                    }
                }

            db.collection("users").document(uid).collection("transactions")
                .order(by: "createdAt", descending: true)
                .addSnapshotListener { snapshot, error in
                    guard let docs = snapshot?.documents else { return }
                    
                    DispatchQueue.main.async {
                        self.transactions = docs.compactMap { doc in
                            let data = doc.data()
                            guard let amount = data["amount"] as? Double,
                                  let typeRaw = data["type"] as? String,
                                  let dateTS = data["transactionDate"] as? Timestamp else { return nil }
                            
                            return Transaction(
                                id: doc.documentID,
                                amount: amount,
                                type: TransactionType(rawValue: typeRaw) ?? .expense,
                                category: data["paymentMode"] as? String ?? "",
                                description: "",
                                date: dateTS.dateValue()
                            )
                        }
                        self.calculateTotals()
                    }
                }
        }
        
        deinit {
            userListener?.remove()
        }



    private func calculateTotals() {
        print("totalIncome......\(totalIncome)")
        totalIncome = transactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }

        totalSpend = transactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

//    func addTransaction(
//        amount: Double,
//        type: TransactionType,
//        paymentMode: String,
//        date: Date
//    ) {
//        guard let uid = Auth.auth().currentUser?.uid else {
//            print("❌ USER NOT LOGGED IN")
//            return
//        }
//
//        let data: [String: Any] = [
//            "amount": amount,
//            "type": type.rawValue, // MUST be lowercase
//            "paymentMode": paymentMode,
//            "transactionDate": Timestamp(date: date),
//            "createdAt": Timestamp(date: Date())
//        ]
//
//        Firestore.firestore()
//            .collection("users")
//            .document(uid)
//            .collection("transactions")
//            .addDocument(data: data) { error in
//                if let error = error {
//                    print("❌ WRITE ERROR:", error.localizedDescription)
//                } else {
//                    print("✅ TRANSACTION SAVED")
//                }
//            }
//    }


}


