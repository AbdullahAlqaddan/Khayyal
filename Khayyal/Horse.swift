//
//  Horse.swift
//  Khayyal
//

//
import Foundation
import SwiftData


@Model
final class Horse {
    var name: String
    var breed: String
    var type: String
    var medals: [String]
    @Attribute(.externalStorage) var imageData: Data?
    var dietPlan: String
    var medicalReport: String
    var breedingHistory: String
    var trainingDays: [String]
    var achievements: String
    
    var isForSale: Bool = false
    var isForBreeding: Bool = false
    var isForLease: Bool = false
    var isGuestTraining: Bool = false
    var ownerName: String = "أنا"
    var trainingProgress: Double = 0.0
    // SECURITY (SR-01/SR-02/SR-05): member ID of the account that owns this record.
    // Set by AccessControl.assignOwner(_:); empty only for records saved by older versions.
    var ownerMemberID: String = ""

    init(name: String, breed: String, type: String, medals: [String] = [], imageData: Data? = nil, dietPlan: String = "", medicalReport: String = "", breedingHistory: String = "", trainingDays: [String] = [], achievements: String = "", isForSale: Bool = false, isForBreeding: Bool = false, isForLease: Bool = false, isGuestTraining: Bool = false, ownerName: String = "أنا", trainingProgress: Double = 0.0) {
        self.name = name
        self.breed = breed
        self.type = type
        self.medals = medals
        self.imageData = imageData
        self.dietPlan = dietPlan
        self.medicalReport = medicalReport
        self.breedingHistory = breedingHistory
        self.trainingDays = trainingDays
        self.achievements = achievements
        self.isForSale = isForSale
        self.isForBreeding = isForBreeding
        self.isForLease = isForLease
        self.isGuestTraining = isGuestTraining
        self.ownerName = ownerName
        self.trainingProgress = trainingProgress
    }
}
