import Foundation

class MidtransService {
    static let shared = MidtransService()
    
    // Pastikan ini adalah hasil Base64 dari "SB-Mid-server-scD_9axVZkpTtJTFNFOnoARa:" (ADA TITIK DUA)
    private let serverKeyBase64 = "TWlkLXNlcnZlci1zY0RfOWF4VlprcFR0SlRGTkZPbm9BUmE6"
    
    func fetchToken(amount: Int, completion: @escaping (String?) -> Void) {
        guard let url = URL(string: "https://app.sandbox.midtrans.com/snap/v1/transactions") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Basic \(serverKeyBase64)", forHTTPHeaderField: "Authorization")
        
        let parameters: [String: Any] = [
            "transaction_details": [
                "order_id": "PRO-\(Int(Date().timeIntervalSince1970))", // Gunakan timestamp agar selalu unik
                "gross_amount": amount
            ]
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters, options: [])
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Network Error: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            if let data = data {
                // Log untuk debug: lihat apa yang dikembalikan Midtrans
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("Midtrans Response: \(jsonString)")
                }
                
                let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                if let token = json?["token"] as? String {
                    completion(token)
                } else {
                    completion(nil)
                }
            }
        }.resume()
    }
}
