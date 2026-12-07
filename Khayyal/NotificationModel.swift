//
//  NotificationModel.swift
//  Khayyal
//


import Foundation

struct AppNotification: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let time: Date
    let type: NotificationType
    let targetTab: Int
}

enum NotificationType {
    case sent
    case received
    case accepted
}
