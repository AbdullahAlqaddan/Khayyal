//
//  KhayyalApp.swift
//  Khayyal
//
//

import SwiftUI
import SwiftData

@main
struct KhayyalApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: [Horse.self])
        }
    }
}
