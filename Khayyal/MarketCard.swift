//
//  MarketCard.swift
//  Khayyal
//
//

import SwiftUI

struct MarketCard: View {
    var type: String
    var name: String
    var price: String
    var owner: String
    var onSendRequest: () -> Void
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 10) {
            HStack {
                Text(type).font(.caption2).bold().padding(5).background(Color.blue.opacity(0.1)).foregroundColor(.blue).cornerRadius(5)
                Spacer()
                Text(name).font(.headline)
            }
            Text("المالك: \(owner)").font(.caption).foregroundColor(.secondary)
            HStack {
                Text(price).bold()
                Spacer()
                Button("تقديم طلب") { onSendRequest() }.buttonStyle(.bordered)
            }
        }
        .padding(.vertical, 8)
    }
}
