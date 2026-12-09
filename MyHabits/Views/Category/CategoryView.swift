import SwiftUI
import SwiftData

struct CategoryView: View {

    @Environment(\.modelContext) private var context

    @State private var categoryName = ""
    @State private var categoryColor = Color.blue
    
    let onApp: () -> Void

    var body: some View {

        VStack(spacing: 16) {
            
            Text("Category Creation")
                .font(.headline)
            
            HStack {
                
                TextField("Category name", text: $categoryName)
                    .textFieldStyle(.roundedBorder)
                
                ColorPicker(
                    "",
                    selection: $categoryColor
                )
            
            }

            Button {

                let category = TaskCategory(
                    name: categoryName,
                    colorHex: categoryColor.toHex()
                )
                
                context.insert(category)

                do {
                    if (!categoryName.isEmpty) {
                        try context.save()
                        categoryName = ""
                        categoryColor = .blue
                    }
                } catch {
                    print(error)
                }
                
            }   label: {
                Text("Create Category")
                    .padding()
            }
            
            .background(Color(red: 0.7, green: 0.7, blue: 0.7))
            .clipShape(RoundedRectangle(cornerRadius: 0.4))
            .padding(4)
            
            
            Button("Return to menu") {
                onApp()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [.blue, .white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
    }
}
