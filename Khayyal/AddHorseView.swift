//
//  AddHorseView.swift
//  Khayyal
//
//
import SwiftUI
import SwiftData
import PhotosUI

struct AddHorseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var selectedBreed = "عربي أصيل"
    @State private var selectedHorseType = "جمال"
    @State private var fatherName = ""
    @State private var fatherBreed = "عربي أصيل"
    @State private var motherName = ""
    @State private var motherBreed = "عربي أصيل"
    @State private var selectedDiet = "شعير"
    @State private var otherDiet = ""
    @State private var selectedMedalCategory = "بطولات الجمال"
    @State private var selectedSpecificMedal = ""
    @State private var selectedRank = "المركز الأول"
    @State private var medals: [String] = []
    @State private var selectedMedicalStatus = "سليم"
    @State private var otherMedical = ""
    @State private var trainingDays: [String] = []
    @State private var trainingProgress = 0.0
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var isGuest = false
    @State private var ownerName = ""
    @State private var showSecurityAlert = false      // SECURITY (SR-07/SR-12)
    @State private var securityMessage = ""

    let breeds = ["عربي أصيل", "إنجليزي", "واهو", "هجين"]
    let horseUsageTypes = ["جمال", "سباق سرعة", "قفز حواجز", "قدرة وتحمل"]
    let diets = ["شعير", "مكعبات بروتين", "برسيم", "أخرى"]
    let medicalStatuses = ["سليم", "إصابة عضلية", "فحص دوري", "أخرى"]
    let weekDays = ["الأحد", "الإثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"]
    let medalsData = [
        "بطولات الجمال": ["بطولة كحيلة", "مهرجان الأمير سلطان الدولي", "بطولة الخالدية الدولية", "كأس كل الأمم"],
        "سباق سرعة": ["كأس السعودية العالمي", "كأس ولي العهد", "كأس الملك فيصل", "ديربي السعودية"],
        "قفز حواجز": ["دورينا", "بطولة الرياض الدولية", "كأس الاتحاد السعودي", "قفز السعودية"],
        "قدرة وتحمل": ["كأس خادم الحرمين الشريفين (العلا)", "سباق درع الاتحاد", "بطولة القدرة الدولية"]
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("الصورة والهوية") {
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        if let data = selectedImageData, let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage).resizable().scaledToFill().frame(height: 120).cornerRadius(10)
                        } else {
                            Label("إضافة صورة", systemImage: "camera.fill").frame(maxWidth: .infinity).frame(height: 100).background(Color.gray.opacity(0.1)).cornerRadius(10)
                        }
                    }
                    .onChange(of: selectedItem) { _, newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                // SECURITY (SR-07): only real images up to 5 MB are accepted
                                if InputValidator.isAcceptableImage(data) {
                                    selectedImageData = data
                                } else {
                                    AuditLogger.log(.inputRejected, target: "horse image", success: false)
                                    securityMessage = SafeErrorMessages.invalidImage
                                    showSecurityAlert = true
                                }
                            }
                        }
                    }
                    TextField("اسم الخيل", text: $name)
                    Picker("السلالة", selection: $selectedBreed) { ForEach(breeds, id: \.self) { Text($0) } }
                    Picker("تخصص الخيل", selection: $selectedHorseType) { ForEach(horseUsageTypes, id: \.self) { Text($0) } }
                }
                
                Section("النسب") {
                    VStack(alignment: .leading) {
                        TextField("اسم الأب", text: $fatherName)
                        Picker("سلالة الأب", selection: $fatherBreed) { ForEach(breeds, id: \.self) { Text($0) } }.pickerStyle(.segmented)
                    }
                    VStack(alignment: .leading) {
                        TextField("اسم الأم", text: $motherName)
                        Picker("سلالة الأم", selection: $motherBreed) { ForEach(breeds, id: \.self) { Text($0) } }.pickerStyle(.segmented)
                    }
                }
                
                Section("سجل البطولات") {
                    Picker("فئة البطولة", selection: $selectedMedalCategory) { ForEach(Array(medalsData.keys), id: \.self) { Text($0) } }
                    Picker("اسم البطولة", selection: $selectedSpecificMedal) { ForEach(medalsData[selectedMedalCategory] ?? [], id: \.self) { Text($0) } }
                    Button("إضافة البطولة") { medals.append("\(selectedSpecificMedal) - \(selectedRank)") }.foregroundColor(.green)
                }

                Section("نواتج التدريب والجدول") {
                    HStack {
                        Text("التقدم:")
                        Slider(value: $trainingProgress, in: 0...100, step: 5)
                        Text("\(Int(trainingProgress))%")
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(weekDays, id: \.self) { day in
                                Text(day).padding(8).background(trainingDays.contains(day) ? Color(hex: "#1A4D2E") : Color.gray.opacity(0.1)).foregroundColor(trainingDays.contains(day) ? .white : .primary).cornerRadius(10).onTapGesture {
                                    if trainingDays.contains(day) { trainingDays.removeAll(where: { $0 == day }) } else { trainingDays.append(day) }
                                }
                            }
                        }
                    }
                }
                
                Section("الرعاية والملكية") {
                    Picker("نظام التغذية", selection: $selectedDiet) { ForEach(diets, id: \.self) { Text($0) } }
                    Picker("الحالة الطبية", selection: $selectedMedicalStatus) { ForEach(medicalStatuses, id: \.self) { Text($0) } }
                    Toggle("خيل مستضاف", isOn: $isGuest)
                    if isGuest { TextField("اسم المالك", text: $ownerName) }
                }
            }
            .navigationTitle("إضافة خيل")
            .toolbar {
                Button("إلغاء") { dismiss() }
                Button("حفظ") { saveHorse() }.disabled(name.isEmpty)
            }
            .alert("تنبيه", isPresented: $showSecurityAlert) {
                Button("حسناً", role: .cancel) { }
            } message: {
                Text(securityMessage)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
    
    func saveHorse() {
        // SECURITY (SR-07): validate all typed input before saving
        if let problem = InputValidator.validateHorseForm(name: name, fatherName: fatherName, motherName: motherName,
                                                          isGuest: isGuest, ownerName: ownerName) {
            AuditLogger.log(.inputRejected, target: "add horse form", success: false)
            securityMessage = problem
            showSecurityAlert = true
            return
        }
        let name = InputValidator.cleaned(self.name)
        let fatherName = InputValidator.cleaned(self.fatherName)
        let motherName = InputValidator.cleaned(self.motherName)
        let ownerName = InputValidator.cleaned(self.ownerName)
        let medals = InputValidator.sanitizedMedals(self.medals)   // SECURITY (SR-02): value integrity

        let horse = Horse(
            name: name, breed: selectedBreed, type: selectedHorseType, medals: medals,
            imageData: selectedImageData, dietPlan: selectedDiet == "أخرى" ? otherDiet : selectedDiet,
            medicalReport: selectedMedicalStatus == "أخرى" ? otherMedical : selectedMedicalStatus,
            breedingHistory: "الأب: \(fatherName) (\(fatherBreed)) / الأم: \(motherName) (\(motherBreed))",
            trainingDays: trainingDays, isGuestTraining: isGuest, ownerName: isGuest ? ownerName : "أنا",
            trainingProgress: trainingProgress
        )
        // SECURITY (SR-02/SR-05): the new record belongs to the signed-in member
        guard AccessControl.assignOwner(horse) else {
            securityMessage = SafeErrorMessages.sessionExpired
            showSecurityAlert = true
            return
        }
        modelContext.insert(horse)
        do {
            try modelContext.save()
            AuditLogger.log(.horseAdded, target: name)
            dismiss()
        } catch {
            // SECURITY (SR-12): generic message to the user, details only in the log
            modelContext.rollback()
            AuditLogger.logError("save horse", error)
            securityMessage = SafeErrorMessages.saveFailed
            showSecurityAlert = true
        }
    }
} 
