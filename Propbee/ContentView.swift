//
//  ContentView.swift
//  Propbee
//
//  Created by Sinan Uçar on 19.06.2025.
//

import SwiftUI

struct ContentView: View {
    
    let domain = "https://www.propbee.com"
    let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
    @State private var selectedTab = 0
    @State private var reloadTrigger = UUID()
    @StateObject private var tokenManager = TokenManager()
    @State private var customUrl = "https://www.propbee.com/Listing"
    @State private var isCustomListing = false
    @State private var backTrigger = UUID()
    @State private var webCanGoBack = false
   
    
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
                // Back Button on the left of the logo (visible only when can go back)
                if webCanGoBack {
                    Button(action: {
                        backTrigger = UUID()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(width: 44, height: 44, alignment: .center)
                    }
                } else {
                    // Invisible spacer to keep the logo centered when button is hidden
                    Color.clear.frame(width: 44, height: 44)
                }
 
                Spacer()
                Button(action: {
                    // Open first tab and refresh
                    selectedTab = 0
                    customUrl = domain + "/Listing"
                    isCustomListing = false
                    reloadTrigger = UUID()
                }) {
                    Image("vertical_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 30)
                }
                Spacer()
                // Spacer to balance the back button on the right
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.top, 10)
            .padding(.bottom, 4)
            .background(Color.white)
            .shadow(color: .gray.opacity(0.2), radius: 2, y: 2)
            
            Divider()
            
            TabView(selection: $selectedTab) {
                WebView(urlString: customUrl, reloadTrigger: $reloadTrigger, backTrigger: $backTrigger, canGoBack: $webCanGoBack)
                    .tabItem {
                        Label("Listing", systemImage: "mappin.and.ellipse")
                    }
                    .tag(0)
                
                WebView(urlString: domain + "/HowItWorks", reloadTrigger: $reloadTrigger, backTrigger: $backTrigger, canGoBack: $webCanGoBack)
                    .tabItem {
                        Label("How It Works", systemImage: "book")
                    }
                    .tag(1)
                
                WebView(urlString: url(for: domain + "/Account/Orders"), reloadTrigger: $reloadTrigger, backTrigger: $backTrigger, canGoBack: $webCanGoBack)
                    .tabItem {
                        Label("My Properties", systemImage: "house")
                    }
                    .tag(2)
                
                WebView(urlString: url(for: domain + "/Account/MyAccountMobile"), reloadTrigger: $reloadTrigger, backTrigger: $backTrigger, canGoBack: $webCanGoBack)
                    .tabItem {
                        Label("My Account", systemImage: "person.circle")
                    }
                    .tag(3)
            }
            
            .onChange(of: selectedTab, initial: true) { _, newValue in
                if newValue == 0 && isCustomListing {
                    
                    customUrl = domain + "/Listing"
                    isCustomListing = false
                    reloadTrigger = UUID()
                } else {
                    reloadTrigger = UUID()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: Notification.Name("NotificationData"))) { notification in
                if let userInfo = notification.userInfo,
                   let listingId = userInfo["listingId"] as? String {
                    
                    let newUrl = domain + "/home-details/mobileapp/pbid_\(listingId)"
                    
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
