//
//  RequestForm.swift
//  Khayyal
//
//


import SwiftUI

struct RequestFormView: View {
    var requestType: String
    var horseName: String
    @Environment(\.dismiss) var dismiss
    @State private var note = ""
    @State private var agreement = "لصاحب الفرس"
    
    var body: some View {
        NavigationStack {
            Form {
                Section("تفاصيل الطلب") {
                    Text("نوع الطلب: \(requestType)")
                    Text("الخيل المستهدف: \(horseName)")
                }
                
                if requestType == "طلب تلقيح" {
                    Section("ملكية الإنتاج المستقبلي") {
                        Picker("الإنتاج يكون", selection: $agreement) {
                            Text("لصاحب الفرس").tag("لصاحب الفرس")
                            Text("لصاحب الحصان").tag("لصاحب الحصان")
                            Text("عرض للبيع (مناصفة)").tag("بيع")
                        }
                    }
                }
                
                Section("ملاحظات إضافية") {
                    TextField("اكتب ملاحظاتك للمالك...", text: $note, axis: .vertical)
                        .lineLimit(3)
                }
                
                Button("إرسال الطلب الرسمي") {
                    dismiss()
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundColor(.green).bold()
            }
            .navigationTitle("تقديم طلب")
            .toolbar { Button("إغلاق") { dismiss() } }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
