//
//  ReceivedRequestCard.swift
//  Khayyal
//
//

import SwiftUI

struct ReceivedRequestCard: View {
    var horseName: String
    var owner: String
    var type: String
    var details: String
    var onAccept: () -> Void
    var onReject: () -> Void
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 12) {
            Text(horseName).font(.headline)
            Text("من: \(owner)").font(.subheadline).foregroundColor(.secondary)
            Text(details).font(.caption).foregroundColor(.gray)
            
            HStack {
                Button(action: onReject) {
                    Text("رفض الطلب").foregroundColor(.red).padding(.horizontal)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Button(action: onAccept) {
                    Text("قبول للتدريب").bold().foregroundColor(.white).padding(.horizontal, 15).padding(.vertical, 8).background(Color.green).cornerRadius(8)
                }
                .buttonStyle(.plain)
            }
        }
        .padding().background(Color.white).cornerRadius(12)
    }
}
