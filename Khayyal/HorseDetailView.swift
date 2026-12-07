//
//  HorseDetailView.swift
//  Khayyal
//
//


import SwiftUI
import UIKit


struct HorseDetailView: View {
    let horse: Horse
    var body: some View {
        ScrollView {
            VStack(alignment: .trailing, spacing: 20) {
                if let data = horse.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage).resizable().scaledToFill().frame(height: 250).clipped()
                } else {
                    Image(systemName: "horse.fill").resizable().scaledToFit().frame(height: 150).padding()
                }
                
                VStack(alignment: .trailing, spacing: 15) {
                    HStack {
                        if horse.isGuestTraining {
                            Text("خيل مستضاف").padding(5).background(Color.orange.opacity(0.1)).foregroundColor(.orange).cornerRadius(5).font(.caption)
                        }
                        Spacer()
                        Text(horse.name).font(.largeTitle).bold()
                    }
                    
                    Divider()
                    
                    DetailInfoSection(title: "البيانات الأساسية", content: "السلالة: \(horse.breed)\nالمالك: \(horse.ownerName)")
                    DetailInfoSection(title: "الإنتاج والجوائز", content: "سجل الإنتاج: \(horse.breedingHistory)\nالبطولات: \(horse.medals.joined(separator: " - "))")
                    DetailInfoSection(title: "خطة التدريب", content: horse.trainingDays.joined(separator: " - "))
                    
                    VStack(alignment: .trailing) {
                        Text("نواتج التدريب الحالية: \(Int(horse.trainingProgress))%").font(.headline)
                        ProgressView(value: horse.trainingProgress, total: 100).tint(.green)
                    }
                }
                .padding()
            }
        }
        .background(Color(hex: "#F5F1E8"))
        .environment(\.layoutDirection, .rightToLeft)
    }
}

struct DetailInfoSection: View {
    var title: String; var content: String
    var body: some View {
        VStack(alignment: .trailing) {
            Text(title).bold().foregroundColor(Color(hex: "#8B6F47"))
            Text(content.isEmpty ? "لا توجد بيانات" : content)
                .padding().frame(maxWidth: .infinity, alignment: .trailing)
                .background(Color.white).cornerRadius(10)
        }
    }
}
