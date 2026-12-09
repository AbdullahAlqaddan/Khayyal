import SwiftUI
import SwiftData

struct MainDashboardView: View {
    var userName: String
    @Binding var selectedTab: Int
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = true
    @Query(sort: \Horse.name) private var allHorses: [Horse]
    // SECURITY (SR-01/SR-11): only records owned by the signed-in member reach the screen
    private var horses: [Horse] { AccessControl.visibleHorses(allHorses) }
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddHorse = false
    @State private var selectedAction: String? = nil
    @State private var showingNotifications = false
    @State private var showingLogoutAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#F5F1E8").ignoresSafeArea()
                VStack(alignment: .trailing, spacing: 0) {
                    
                    VStack(alignment: .trailing, spacing: 5) {
                        Text("أهلاً، \(userName)")
                            .font(.largeTitle).bold()
                            .foregroundColor(Color(hex: "#1A4D2E"))
                        Text("إليك نظرة سريعة على إسطبلك اليوم")
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity, alignment: .trailing)

                    List {
                        Section {
                            VStack(alignment: .trailing, spacing: 15) {
                                Text("إجراءات سريعة")
                                    .font(.headline)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 15) {
                                        QuickActionCard(title: "إضافة خيل", icon: "plus.circle.fill", color: "#1A4D2E") {
                                            showingAddHorse = true
                                        }
                                        QuickActionCard(title: "جدول التدريب", icon: "figure.equestrian.sports", color: "#2E7D32") {
                                            selectedAction = "التدريب"
                                        }
                                        QuickActionCard(title: "سجل البطولات", icon: "trophy.fill", color: "#8B6F47") {
                                            selectedAction = "البطولات"
                                        }
                                        QuickActionCard(title: "جدول الغذاء", icon: "leaf.fill", color: "#455A64") {
                                            selectedAction = "الغذاء"
                                        }
                                        QuickActionCard(title: "تقارير طبية", icon: "cross.case.fill", color: "#C62828") {
                                            selectedAction = "التقارير"
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 10)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                        }
                        
                        Section(header: Text("إصطبلاتي").font(.headline).foregroundColor(.primary)) {
                            if horses.isEmpty {
                                ContentUnavailableView("لا توجد خيول", systemImage: "horse.fill")
                                    .listRowBackground(Color.clear)
                            } else {
                                ForEach(horses) { horse in
                                    NavigationLink(destination: HorseDetailView(horse: horse)) {
                                        HStack(spacing: 15) {
                                            if let data = horse.imageData, let uiImage = UIImage(data: data) {
                                                Image(uiImage: uiImage)
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: 55, height: 55)
                                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                            } else {
                                                Image(systemName: "star.fill")
                                                    .frame(width: 55, height: 55)
                                                    .background(Color.gray.opacity(0.1))
                                                    .cornerRadius(12)
                                            }
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(horse.name).font(.headline).foregroundColor(.primary)
                                                let estimatedValue = 100000 + (horse.medals.count * 50000)
                                                Text("القيمة: \(estimatedValue) ر.س")
                                                    .font(.caption).bold().foregroundColor(.green)
                                            }
                                            Spacer()
                                            if horse.isGuestTraining {
                                                Text("مستضاف").font(.caption2).padding(5).background(Color.orange.opacity(0.1)).foregroundColor(.orange).cornerRadius(6)
                                            }
                                        }
                                    }
                                }
                                .onDelete(perform: deleteHorseAtOffsets)
                                .listRowBackground(Color.white)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("خيّال")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingLogoutAlert = true }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton().foregroundColor(Color(hex: "#1A4D2E"))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddHorse = true }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddHorse) { AddHorseView() }
            .sheet(item: $selectedAction) { action in
                ActionSummaryView(actionType: action, horses: horses)
            }
            .alert("تسجيل الخروج", isPresented: $showingLogoutAlert) {
                Button("خروج", role: .destructive) {
                    isLoggedIn = false
                }
                Button("إلغاء", role: .cancel) { }
            } message: {
                Text("هل أنت متأكد أنك تريد تسجيل الخروج؟")
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func deleteHorseAtOffsets(offsets: IndexSet) {
        let visible = horses
        for index in offsets {
            let horse = visible[index]
            // SECURITY (SR-02/SR-05): ownership is re-checked before every delete
            guard AccessControl.canModify(horse) else {
                AuditLogger.log(.accessDenied, target: "delete horse", success: false)
                continue
            }
            AuditLogger.log(.horseDeleted, target: horse.name)
            modelContext.delete(horse)
        }
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            AuditLogger.logError("delete horse", error)   // SECURITY (SR-12): details only in the log
        }
    }
}

struct ActionSummaryView: View {
    var actionType: String
    var horses: [Horse]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List(horses) { horse in
                HStack(spacing: 15) {
                    if let data = horse.imageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage).resizable().scaledToFill().frame(width: 50, height: 50).clipShape(Circle())
                    } else {
                        Image(systemName: "horse.fill").frame(width: 50, height: 50).background(Color.gray.opacity(0.1)).clipShape(Circle())
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(horse.name).font(.headline)
                        
                        Group {
                            if actionType == "التدريب" {
                                VStack(alignment: .leading) {
                                    ProgressView(value: horse.trainingProgress, total: 100).tint(.green).frame(width: 80)
                                    Text("الأيام: \(horse.trainingDays.joined(separator: " - "))").font(.caption2).foregroundColor(.secondary)
                                }
                            } else if actionType == "التقارير" {
                                Text(horse.medicalReport.isEmpty ? "لا توجد ملاحظات طبية" : horse.medicalReport)
                                    .font(.caption).foregroundColor(.secondary)
                            } else if actionType == "البطولات" {
                                Text(horse.medals.isEmpty ? "لا توجد بطولات مسجلة" : horse.medals.joined(separator: " | "))
                                    .font(.caption).foregroundColor(.secondary)
                            } else if actionType == "الغذاء" {
                                Text(horse.dietPlan)
                                    .font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .navigationTitle(actionType)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
