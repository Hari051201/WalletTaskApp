//
//  AddCardScreen.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import Combine

class CardViewModel: ObservableObject {
    @Published var cards: [CardModel] = []
    @Published var amount: String = ""

    func addDummyCard() {
            let isMasterCard = cards.count % 2 == 0
            addCard(
                holderName: "HariKrishnan",
                cardNumber: isMasterCard ? "3344 - 3467 - 3421 - 2323" : "3344 - 9988 - 4567 - 2323",
                expiry: "22 / 24",
                brand: isMasterCard ? "MASTERCARD" : "VISA"
            )
        }
    func addCard(
        holderName: String,
        cardNumber: String,
        expiry: String,
        brand: String
    ) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        let data: [String: Any] = [
            "holderName": holderName,
            "cardNumber": cardNumber,
            "expiry": expiry,
            "brand": brand
        ]

        Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("cards")
            .addDocument(data: data)
    }
    
    func fetchCards() {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("cards")
            .addSnapshotListener { snapshot, _ in
                guard let docs = snapshot?.documents else { return }

                DispatchQueue.main.async {
                    self.cards = docs.map {
                        CardModel(
                            id: $0.documentID,
                            holderName: $0["holderName"] as? String ?? "",
                            cardNumber: $0["cardNumber"] as? String ?? "",
                            expiry: $0["expiry"] as? String ?? "",
                            brand: $0["brand"] as? String ?? ""
                        )
                    }
                }
            }
    }
}


struct AddCardView: View {
    @StateObject private var vm = CardViewModel()
    @State private var showScanner = false
    @State private var showError = false
    @State private var alertMessage = ""
    @State private var selectedCardIndex = 0

    var body: some View {
        VStack(spacing: 20) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(0..<vm.cards.count, id: \.self) { index in
                        CardSelectionRow(card: vm.cards[index], isSelected: selectedCardIndex == index)
                            .onTapGesture { selectedCardIndex = index }
                    }
                }
                .padding()
            }
            .frame(height: 80)
            
            if !vm.cards.isEmpty {
                CardView(card: vm.cards[selectedCardIndex])
            }

            VStack(spacing: 25) {
                Button {
                    // Validation: Ensure amount is entered before scanning
                    if let amount = Double(vm.amount), amount > 0 {
                        showScanner = true
                    } else {
                        alertMessage = "Please enter a valid amount first."
                        showError = true
                    }
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 60))
                        Text("Scan QR to Send")
                            .font(.headline)
                    }
                    .foregroundColor(.blue)
                }

                TextField("Enter amount", text: $vm.amount)
                    .keyboardType(.decimalPad)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)

                Button {
                    vm.addDummyCard()
                } label: {
                    Text("ADD NEW CARD")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                }
                .padding(.horizontal)
            }
            Spacer()
        }
        .navigationTitle("Transfer")
        .sheet(isPresented: $showScanner) {
            QRScannerView { scannedUID in
                showScanner = false
                handleScanResult(scannedUID)
            }
        }
        .alert(isPresented: $showError) {
            Alert(title: Text("Transfer Status"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
        .onAppear { vm.fetchCards() }
    }

    private func handleScanResult(_ uid: String) {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        if uid == currentUID {
            alertMessage = "You cannot send money to yourself."
            showError = true
            return
        }

        guard let amount = Double(vm.amount), amount > 0 else {
            alertMessage = "Invalid amount."
            showError = true
            return
        }

        transferBalance(toUserId: uid, amount: amount)
    }

    func transferBalance(toUserId receiverId: String, amount: Double) {
        guard let senderId = Auth.auth().currentUser?.uid else { return }

        let db = Firestore.firestore()
        let senderRef = db.collection("users").document(senderId)
        let receiverRef = db.collection("users").document(receiverId)

        receiverRef.getDocument { (document, error) in
            if let document = document, document.exists {
                
                db.runTransaction({ (transaction, errorPointer) -> Any? in
                    let senderSnap: DocumentSnapshot
                    
                    do {
                        try senderSnap = transaction.getDocument(senderRef)
                    } catch let fetchError as NSError {
                        errorPointer?.pointee = fetchError
                        return nil
                    }

                    let senderBalance = senderSnap.data()?["balance"] as? Double ?? 0
                    if senderBalance < amount {
                        let error = NSError(
                            domain: "TransferError",
                            code: 1,
                            userInfo: [NSLocalizedDescriptionKey: "Insufficient balance"]
                        )
                        errorPointer?.pointee = error
                        return nil
                    }
                    transaction.updateData(["balance": senderBalance - amount], forDocument: senderRef)
                    transaction.updateData(["balance": FieldValue.increment(amount)], forDocument: receiverRef)

                    let senderTxnRef = senderRef.collection("transactions").document()
                    transaction.setData([
                        "amount": amount,
                        "type": "expense",
                        "paymentMode": "QR Transfer",
                        "date": Timestamp(date: Date())
                    ], forDocument: senderTxnRef)

                    let receiverTxnRef = receiverRef.collection("transactions").document()
                    transaction.setData([
                        "amount": amount,
                        "type": "income",
                        "paymentMode": "QR Transfer",
                        "date": Timestamp(date: Date())
                    ], forDocument: receiverTxnRef)

                    return nil
                }) { (object, error) in
                    if let error = error {
                        self.alertMessage = "❌ Transfer failed: \(error.localizedDescription)"
                        self.showError = true
                    } else {
                        self.alertMessage = "✅ Successfully transferred €\(amount)"
                        self.showError = true
                        self.vm.amount = ""
                    }
                }
                
            } else {
                self.alertMessage = "Scanned user (ID: \(receiverId)) does not exist in our system."
                self.showError = true
            }
        }
    }
}

struct CardListRow: View {
    let card: CardModel
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: "creditcard.fill")
                .foregroundColor(.blue)
                .frame(width: 40)

            VStack(alignment: .leading) {
                Text(card.brand)
                    .font(.subheadline).bold()
                Text(maskCardNumber(card.cardNumber))
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isSelected ? .green : .gray)
                .font(.title3)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
    private func maskCardNumber(_ number: String) -> String {
        let lastFour = number.suffix(4)
        return "**** **** **** \(lastFour)"
    }
}

struct CardView: View {

    let card: CardModel

    var body: some View {
        ZStack(alignment: .topLeading) {

            LinearGradient(
                colors: [.purple, .blue],
                startPoint: .leading,
                endPoint: .trailing
            )
            .cornerRadius(16)

            VStack(alignment: .leading, spacing: 12) {

                HStack {
                    Text(card.brand)
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()

                    Text("EXPIRY DATE\n\(card.expiry)")
                        .font(.caption)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.trailing)
                }

                Spacer()

                Text(card.cardNumber)
                    .font(.title3)
                    .foregroundColor(.white)

                HStack {
                    Text(card.holderName)
                        .foregroundColor(.white)

                    Spacer()

                    Text("***")
                        .foregroundColor(.white)
                }
            }
            .padding()
        }
        .frame(height: 180)
        .padding(.horizontal)
    }
}

struct CardSelectionRow: View {
    let card: CardModel
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Text(card.brand)
                .font(.caption).bold()
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isSelected ? .green : .gray)
        }
        .padding(10)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(radius: 1)
    }
}


#Preview {
    AddCardView()
}
