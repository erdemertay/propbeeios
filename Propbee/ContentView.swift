//
//  ContentView.swift
//  Propbee
//
//  Created by Sinan Uçar on 19.06.2025.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var reloadTrigger = UUID()
    @StateObject private var tokenManager = TokenManager()
    @State private var customUrl = "https://test.propbee.com/Listing"
    @State private var isCustomListing = false
    let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
    
    func url(for base: String) -> String {
        var components = URLComponents(string: base)!
        components.queryItems = [
            URLQueryItem(name: "deviceId", value: deviceId),
            URLQueryItem(name: "platform", value: "apns"),
            URLQueryItem(name: "token", value: tokenManager.firebaseToken)
            
        ]
        return components.url!.absoluteString
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Logo Bar
            HStack {
                Spacer()
                Image("vertical_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 30)
                Spacer()
            }
            .padding(.top, 10)
            .padding(.bottom, 4)
            .background(Color.white)
            .shadow(color: .gray.opacity(0.2), radius: 2, y: 2)
            
            Divider()
            
            TabView(selection: $selectedTab) {
                WebView(urlString: customUrl, reloadTrigger: $reloadTrigger)
                    .tabItem {
                        Label("Listing", systemImage: "mappin.and.ellipse")
                    }
                    .tag(0)
                
                WebView(urlString: "https://test.propbee.com/HowItWorks", reloadTrigger: $reloadTrigger)
                    .tabItem {
                        Label("How It Works", systemImage: "book")
                    }
                    .tag(1)
                
                WebView(urlString: url(for: "https://test.propbee.com/Account/Orders"), reloadTrigger: $reloadTrigger)
                    .tabItem {
                        Label("My Properties", systemImage: "house")
                    }
                    .tag(2)
                
                WebView(urlString: url(for: "https://test.propbee.com/Account/MyAccountMobile"), reloadTrigger: $reloadTrigger)
                    .tabItem {
                        Label("My Account", systemImage: "person.circle")
                    }
                    .tag(3)
            }
            .onChange(of: selectedTab, initial: true) { _, newValue in
                if newValue == 0 && isCustomListing {
                    
                    customUrl = "https://test.propbee.com/Listing"
                    isCustomListing = false
                    reloadTrigger = UUID()
                } else {
                    reloadTrigger = UUID()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: Notification.Name("NotificationData"))) { notification in
                if let userInfo = notification.userInfo,
                   let listingId = userInfo["listingId"] as? String {
                    
                    let newUrl = "https://test.propbee.com/home-details/mobileapp/pbid_\(listingId)"
                    
                    customUrl = newUrl
                    isCustomListing = true
                    selectedTab = 0
                    reloadTrigger = UUID()
                }
                if let userInfo = notification.userInfo,
                   let _ = userInfo["myproperties"] as? String {
                    selectedTab = 2
                    reloadTrigger = UUID()
                }
            }
        }
    }
}

