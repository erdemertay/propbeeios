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

    var body: some View {
        TabView(selection: $selectedTab) {
            WebView(urlString: "https://test.propbee.com/Listing", reloadTrigger: $reloadTrigger)
                .tabItem {
                    Label("Listing", systemImage: "mappin.and.ellipse")
                }
                .tag(0)

            WebView(urlString: "https://test.propbee.com/HowItWorks", reloadTrigger: $reloadTrigger)
                .tabItem {
                    Label("How It Works", systemImage: "book")
                }
                .tag(1)

            WebView(urlString: "https://test.propbee.com/Account/Orders", reloadTrigger: $reloadTrigger)
                .tabItem {
                    Label("My Properties", systemImage: "house")
                }
                .tag(2)

            WebView(urlString: "https://test.propbee.com/Account/Settings", reloadTrigger: $reloadTrigger)
                .tabItem {
                    Label("My Account", systemImage: "person.circle")
                }
                .tag(3)
        }
        .onChange(of: selectedTab, initial: true) { _, _ in
            // Her sekme değişiminde reload tetiklenir
            reloadTrigger = UUID()
        }
    }
}
