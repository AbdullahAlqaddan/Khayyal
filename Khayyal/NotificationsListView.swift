//
//  NotificationsListView.swift
//  Khayyal
//
//

import SwiftUI

struct NotificationsListView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedTab: Int
    
    let notifications = [
        AppNotification(title: "طلب مستلم", message: "وصلك طلب تدريب جديد للخيل 'شاهين'", time: Date(), type: .received, targetTab: 1),
        AppNotification(title: "تم القبول", message: "قبلت تدريب الخيل 'رعد'. اضغط للانتقال للإسطبل", time: Date(), type: .accepted, targetTab: 0),
        AppNotification(title: "طلب مرسل", message: "تم إرسال طلبك بنجاح", time: Date(), type: .sent, targetTab: 1)
    ]
    
    var body: some View {
        NavigationStack {
            List(notifications) { notification in
                Button(action: {
                    selectedTab = notification.targetTab
                    dismiss()
                }) {
                    HStack(spacing: 15) {
                        Circle()
                            .fill(colorForType(notification.type))
                            .frame(width: 8, height: 8)
                        
                        VStack(alignment: .trailing, spacing: 5) {
                            Text(notification.title).font(.headline).foregroundColor(.primary)
                            Text(notification.message).font(.subheadline).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.left").font(.caption).foregroundColor(.gray)
                    }
                }
                .padding(.vertical, 5)
            }
            .navigationTitle("التنبيهات")
            .toolbar { Button("إغلاق") { dismiss() } }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
    
    func colorForType(_ type: NotificationType) -> Color {
        switch type {
        case .sent: return .blue
        case .received: return .orange
        case .accepted: return .green
        }
    }
}
