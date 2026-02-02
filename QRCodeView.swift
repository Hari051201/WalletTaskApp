//
//  QRCodeView.swift
//  WalletTask
//
//  Created by M PRASHANTH on 31/01/26.
//

import SwiftUI
import FirebaseAuth
import CoreImage.CIFilterBuiltins

struct QRCodeView: View {
    
    let context = CIContext()
    let filter = CIFilter.qrCodeGenerator()
    
    var body: some View {
        if let uid = Auth.auth().currentUser?.uid {
            Image(uiImage: generateQRCode(from: uid))
                .resizable()
                .interpolation(.none)
                .scaledToFit()
                .frame(width: 250, height: 250)
        }
    }
    
    func generateQRCode(from string: String) -> UIImage {
        filter.message = Data(string.utf8)
        
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let output = filter.outputImage!.transformed(by: transform)
        
        let cgimg = context.createCGImage(output, from: output.extent)!
        return UIImage(cgImage: cgimg)
    }
}


#Preview {
    QRCodeView()
}
