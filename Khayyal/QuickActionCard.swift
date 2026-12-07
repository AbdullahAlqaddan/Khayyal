//
//  QuickActionCard.swift
//  Khayyal
//
//


import SwiftUI

struct QuickActionCard: View {
    var title: String
    var icon: String
    var color: String
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption)
                    .bold()
                    .foregroundColor(.white)
            }
            .frame(width: 100, height: 100)
            .background(Color(hex: color))
            .cornerRadius(20)
        }
    }
}
extension String: Identifiable {
    public var id: String { self }
}
