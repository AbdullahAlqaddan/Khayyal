//
//  CompetitionsView.swift
//  Khayyal
//
//


import SwiftUI

struct CompetitionsView: View {
    let comps = [
        ("كأس الملك للقدرة", "العلا", "25 مايو", "https://bit.ly/3UzY5pZ"),
        ("بطولة كحيلة للجمال", "الرياض", "10 يونيو", "https://bit.ly/4aWv8F1"),
        ("كأس ولي العهد", "الطائف", "15 أغسطس", "https://bit.ly/3W9LqH5")
    ]
    
    var body: some View {
        NavigationStack {
            List(comps, id: \.0) { comp in
                HStack(spacing: 15) {
                    AsyncImage(url: URL(string: comp.3)) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Color.gray.opacity(0.2)
                    }
                    .frame(width: 80, height: 60).cornerRadius(8).clipped()
                    
                    VStack(alignment: .trailing) {
                        Text(comp.0).font(.headline)
                        Text(comp.1).font(.subheadline).foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(comp.2).font(.caption).padding(8).background(Color(hex: "#8B6F47").opacity(0.1)).cornerRadius(8)
                }
            }
            .navigationTitle("المسابقات المتاحة")
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}
