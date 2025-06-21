//
//  TokenManager.swift
//  Propbee
//
//  Created by Sinan Uçar on 21.06.2025.
//

import Foundation
import FirebaseMessaging
import Combine
import UIKit

class TokenManager: ObservableObject {
    @Published var firebaseToken: String = ""
    @Published var deviceId: String = ""

    init() {
        self.deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
        fetchToken()
    }

    func fetchToken(retryCount: Int = 3) {
        Messaging.messaging().token { token, error in
            if let token = token {
                DispatchQueue.main.async {
                    self.firebaseToken = token
                    print("✅ Firebase Token: \(token)")
                }
            } else {
                print("❌ Error \(error?.localizedDescription ?? "unknown")")
                
                // retry logic
                if retryCount > 0 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        self.fetchToken(retryCount: retryCount - 1)
                    }
                }
            }
        }
    }
}
