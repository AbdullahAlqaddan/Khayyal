//
//  MarketView.swift
//  Khayyal
//
//
import SwiftUI
import SwiftData

struct Request: Identifiable {
    let id: String
    let horseName: String
    let owner: String
    let breed: String
    let type: String
    let medals: [String]
    let diet: String
    let medical: String
    let breeding: String
    let details: String
}

struct MarketView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var selectedMainTab: Int
    @Query private var allHorses: [Horse]
    @State private var selectedSubTab = 0
    @State private var showingSellSheet = false
    @State private var myHorsesInMarket: [(name: String, price: String)] = []
    @State private var showAlert = false
    
    @State private var receivedRequests = [
        Request(id: "1", horseName: "كحيلان", owner: "إسطبل الصقر", breed: "عربي أصيل", type: "جمال", medals: ["الخالدية - الأول"], diet: "مكعبات", medical: "سليم", breeding: "الأب: حمداني / الأم: عبية", details: "طلب تدريب شهر")
    ]
    @State private var sentRequests = ["شهاب", "نجمة"]

    // SECURITY (SR-05/T-08): only the member's own (not hosted) horses can be listed
    var myPersonalHorses: [Horse] { AccessControl.listableHorses(allHorses) }
    
    var body: some View {
        NavigationStack {
            VStack {
                Picker("القائمة", selection: $selectedSubTab) {
                    Text("السوق").tag(0)
                    Text("المرسلة").tag(1)
                    Text("المستلمة").tag(2)
                }
                .pickerStyle(.segmented).padding()
                
                if selectedSubTab == 0 {
                    List {
                        Button(action: { showingSellSheet = true }) {
                            Label("عرض خيل من إسطبلي للبيع", systemImage: "tag.fill")
                                .frame(maxWidth: .infinity).padding().background(Color(hex: "#1A4D2E")).foregroundColor(.white).cornerRadius(10)
                        }
                        if !myHorsesInMarket.isEmpty {
                            Section("خيولي المعروضة") {
                                ForEach(myHorsesInMarket, id: \.name) { item in
                                    HStack {
                                        Text(item.name).bold()
                                        Spacer()
                                        Text(item.price).foregroundColor(.green).bold()
                                    }
                                }
                            }
                        }
                        Section("السوق العام") {
                            MarketCard(type: "للبيع", name: "صقر الجزيرة", price: "120,000 ر.س", owner: "إسطبل الخالدية") { }
                        }
                    }
                } else if selectedSubTab == 1 {
                    List(sentRequests, id: \.self) { name in
                        HStack {
                            Image(systemName: "paperplane.fill").foregroundColor(.blue)
                            Text("طلب شراء: \(name)")
                            Spacer()
                            Text("قيد الانتظار").font(.caption).padding(5).background(Color.orange.opacity(0.1)).foregroundColor(.orange).cornerRadius(6)
                        }
                    }
                } else {
                    List(receivedRequests) { req in
                        ReceivedRequestCard(
                            horseName: req.horseName,
                            owner: req.owner,
                            type: req.type,
                            details: req.details,
                            onAccept: { acceptHorse(req) },
                            onReject: {
                                AuditLogger.log(.trainingRequestRejected, target: req.horseName)   // SECURITY (SR-06)
                                withAnimation { receivedRequests.removeAll { $0.id == req.id } }
                            }
                        )
                    }
                }
            }
            .navigationTitle("سوق الخيل")
            .sheet(isPresented: $showingSellSheet) {
                SellHorsePickerView(myHorses: myPersonalHorses) { name, price in
                    myHorsesInMarket.append((name, price))
                    showAlert = true
                }
            }
            .alert("نجاح", isPresented: $showAlert) { Button("تم") {} } message: { Text("تم إضافة خيلك للسوق بنجاح.") }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    func acceptHorse(_ req: Request) {
        let newHorse = Horse(
            name: req.horseName,
            breed: req.breed,
            type: req.type,
            medals: req.medals,
            imageData: nil,
            dietPlan: req.diet,
            medicalReport: req.medical,
            breedingHistory: req.breeding,
            trainingDays: ["الأحد", "الثلاثاء"],
            isGuestTraining: true,
            ownerName: req.owner,
            trainingProgress: 0.0
        )
        // SECURITY (SR-02/SR-05): the hosted horse is stored under the signed-in member's account
        guard AccessControl.assignOwner(newHorse) else {
            AuditLogger.log(.accessDenied, target: "accept request", success: false)
            return
        }
        modelContext.insert(newHorse)
        do {
            try modelContext.save()
            AuditLogger.log(.trainingRequestAccepted, target: req.horseName)
        } catch {
            modelContext.rollback()
            AuditLogger.logError("accept request", error)   // SECURITY (SR-12)
            return
        }
        withAnimation { receivedRequests.removeAll { $0.id == req.id } }
    }
}

struct SellHorsePickerView: View {
    let myHorses: [Horse]
    var onSelect: (String, String) -> Void
    @State private var price = ""
    @State private var showPriceError = false   // SECURITY (SR-07)
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("حدد سعر البيع") {
                    TextField("السعر (مثلاً: 50,000 ر.س)", text: $price).keyboardType(.numberPad)
                    if showPriceError {
                        Text(SafeErrorMessages.invalidPrice).font(.caption).foregroundColor(.red)
                    }
                }
                Section("اختر الخيل") {
                    if myHorses.isEmpty {
                        Text("لا توجد خيول مملوكة للعرض").foregroundColor(.secondary)
                    } else {
                        ForEach(myHorses) { horse in
                            Button(action: {
                                // SECURITY (SR-07/SR-05/T-08): valid price AND the member owns this horse
                                guard InputValidator.isValidPrice(price) else {
                                    showPriceError = true
                                    AuditLogger.log(.listingRejected, target: "invalid price", success: false)
                                    return
                                }
                                guard AccessControl.canList(horse) else {
                                    AuditLogger.log(.listingRejected, target: "not owner", success: false)
                                    return
                                }
                                AuditLogger.log(.listingCreated, target: horse.name)
                                onSelect(horse.name, InputValidator.cleaned(price))
                                dismiss()
                            }) {
                                HStack {
                                    Text(horse.name)
                                    Spacer()
                                    Image(systemName: "chevron.left").font(.caption).foregroundColor(.gray)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("عرض للبيع")
            .toolbar { Button("إلغاء") { dismiss() } }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
