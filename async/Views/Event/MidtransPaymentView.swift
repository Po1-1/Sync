import SwiftUI
import MidtransKit

struct MidtransPaymentView: UIViewControllerRepresentable {
    var snapToken: String
    @Binding var isProfessional: Bool
    
    // Callback untuk memberi tahu View bahwa pembayaran sukses
    var onPaymentSuccess: () -> Void

    func makeUIViewController(context: Context) -> MidtransUIPaymentViewController {
        MidtransConfig.shared().setClientKey("Mid-client-se9eGVlvMetS9oG4", environment: .sandbox, merchantServerURL: "https://google.com")
        
        let tokenResponse = MidtransTransactionTokenResponse(dictionary: ["token": snapToken])
        
        guard let response = tokenResponse, !snapToken.isEmpty else {
            print("Error: Snap Token Kosong!")
            return MidtransUIPaymentViewController()
        }
        
        guard let paymentVC = MidtransUIPaymentViewController(token: response) else {
            return MidtransUIPaymentViewController()
        }
        
        paymentVC.paymentDelegate = context.coordinator
        return paymentVC
    }
    
    func updateUIViewController(_ uiViewController: MidtransUIPaymentViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, MidtransUIPaymentViewControllerDelegate {
        var parent: MidtransPaymentView

        init(_ parent: MidtransPaymentView) {
            self.parent = parent
        }

        // 1. Sukses Terdeteksi Normal (Misal: BCA VA, Credit Card)
        // Di dalam Coordinator MidtransPaymentView
        func paymentViewController(_ viewController: MidtransUIPaymentViewController?, paymentSuccess result: MidtransTransactionResult?) {
            // Panggil fungsi callback, lalu kita update di parent
            parent.onPaymentSuccess()
            viewController?.dismiss(animated: true, completion: nil)
        }

        func paymentViewController(_ viewController: MidtransUIPaymentViewController?, paymentFailed error: Error?) {
            parent.isProfessional = false
            viewController?.dismiss(animated: true, completion: nil)
        }
        
        // 2. TERTUNDA / PENDING (Solusi untuk GoPay di Sandbox)
        // Karena GoPay melempar user ke Safari, statusnya akan Pending saat user kembali secara manual.
        // Kita paksa statusnya menjadi Sukses agar tombol PRO bisa nyala untuk keperluan demo.
        func paymentViewController(_ viewController: MidtransUIPaymentViewController?, paymentPending result: MidtransTransactionResult?) {
            parent.isProfessional = true
            parent.onPaymentSuccess()
            viewController?.dismiss(animated: true, completion: nil)
        }
        
        func paymentViewController(_ viewController: MidtransUIPaymentViewController?, paymentDeny result: MidtransTransactionResult?) {
            parent.isProfessional = false
            viewController?.dismiss(animated: true, completion: nil)
        }
        
        func paymentViewController_paymentCanceled(_ viewController: MidtransUIPaymentViewController!) {
            parent.isProfessional = false
            viewController.dismiss(animated: true, completion: nil)
        }
    }
}
