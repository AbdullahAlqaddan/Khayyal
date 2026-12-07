//
//  MainTabView.swift
//  Khayyal
//
//


import SwiftUI

struct MainTabView: View {
    var userName: String
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MainDashboardView(userName: userName, selectedTab: $selectedTab)
                .tabItem { Label("إصطبلاتي", systemImage: "house.fill") }
                .tag(0)
            
            MarketView(selectedMainTab: $selectedTab)
                .tabItem { Label("السوق", systemImage: "cart.fill") }
                .tag(1)
            
            NewsView()
                .tabItem { Label("الأخبار", systemImage: "newspaper.fill") }
                .tag(2)
            
            CompetitionsView()
                .tabItem { Label("المسابقات", systemImage: "trophy.fill") }
                .tag(3)
        }
        .accentColor(Color(hex: "#1A4D2E"))
        .environment(\.layoutDirection, .rightToLeft)
    }
}
