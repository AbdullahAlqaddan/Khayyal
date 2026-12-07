//
//  NewsView.swift
//  Khayyal
//
//

import SwiftUI

struct NewsView: View {
    var body: some View {
        NavigationStack {
            List {
                NewsContentCard(title: "البطل 'عز' يحقق ذهبية دبي", desc: "بقيادة المدرب عبدالله، حقق الخيل 'عز' المركز الأول في بطولة جمال الخيل الدولية.", icon: "trophy.fill")
                NewsContentCard(title: "افتتاح إسطبل 'الفرسان' في الخرج", desc: "تم افتتاح أحدث مركز تدريب لاستقبال الخيول المستضافة وتجهيزها للبطولات.", icon: "house.fill")
                NewsContentCard(title: "المدرب فهد يحقق أفضل نواتج تدريب", desc: "أعلنت لجنة التقييم عن تحقيق المدرب فهد نسبة نجاح 95% في تطوير أداء خيول السباق.", icon: "figure.equestrian.sports")
            }
            .navigationTitle("أخبار الفروسية")
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

struct NewsContentCard: View {
    var title: String; var desc: String; var icon: String
    var body: some View {
        VStack(alignment: .trailing, spacing: 10) {
            Image(systemName: icon).font(.largeTitle).foregroundColor(Color(hex: "#1A4D2E"))
            Text(title).font(.headline)
            Text(desc).font(.subheadline).foregroundColor(.secondary)
        }
        .padding()
    }
}
