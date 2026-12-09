
import SwiftUI
import SwiftData
import Playgrounds

struct AppView: View {
    
    let onBack: () -> Void
    let onTasks: () -> Void
    let onTasksCreate: () -> Void
    let onCategories: () -> Void
    let onCategoriesView: () -> Void
    
    @Query private var categories: [TaskCategory]
    @Environment(\.modelContext) private var modelContext
    @State private var categoryName = ""
    @State private var categoryColor = Color.blue
    
    var body: some View {
        VStack() {
            Text("MAIN MENU")
                .font(.largeTitle)
                .bold()
            
            VStack {
                HStack {
                    Text("CATEGORIES")
                        .padding(10)
                        .font(.largeTitle)
                        .bold()

                    Spacer()
                }
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack() {
                        ForEach(categories) { category in

                            HStack(spacing: 0) {

                                Text(category.name)
                                    .font(.headline)
                                
                                Spacer()
                                
                                Button(role: .destructive) {
                                    modelContext.delete(category)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                
//                                Spacer()
//
//                                HStack {
////                                    Button {
////                                        // Edit category
////                                    } label: {
////                                        Label("Edit", systemImage: "pencil")
////                                    }
//                                    Spacer()
//
//                                    Spacer()
//
//                                    Button(role: .destructive) {
//                                        modelContext.delete(category)
//                                    } label: {
//                                        Image(systemName: "trash")
//                                    }
//                                }
                            }
                            .padding()
                            .frame(width: 160, height: 120)
                            .background(Color(hex: category.colorHex).opacity(0.8))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding(.horizontal)
                }

                HStack(spacing: 5) {

                    Button("Create Category") {
                        onCategories()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(red: 0, green: 0, blue: 0.5))
                    .foregroundStyle(.white)
                    .cornerRadius(5)

                    Button("View Category") {
                        onCategoriesView()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(red: 0, green: 0, blue: 0.5))
                    .foregroundStyle(.white)
                    .cornerRadius(5)
                }
                .padding(.horizontal, 5)
            }
            
            
            // app arrangements
            VStack {
                
                HStack {
                    Text("TASKS")
                        .padding(20)
                        .font(.largeTitle)
                        .bold()

                    Spacer()
                }
     
                HStack(spacing: 5) {
                    
                    Button("Create Tasks") {
                        onTasksCreate()
                    }
                    
                    .padding()
                    .background(Color(red: 0, green: 0, blue: 0.5))
                    .foregroundStyle(.white)
                    
                    
                    Button("Log Tasks") {
                        
                    }
                    .padding()
                    .background(Color(red: 0, green: 0, blue: 0.5))
                    .foregroundStyle(.white)
            
                    
                    Button("View Tasks") {
                        onTasks()
                    }
                    .padding()
                    .background(Color(red: 0, green: 0, blue: 0.5))
                    .foregroundStyle(.white)
                    
                    
                }
            }
        
//
            Spacer()
                
//            Text("Copyright Azuritelakes")
            
            Button("Back to Onboarding") {
                onBack()
            }
            
            
        }
//        .padding()
//        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [.green, .white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
    }
}
