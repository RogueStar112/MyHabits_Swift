import SwiftUI
import SwiftData

struct CategoryListView: View {

    @Query private var categories: [TaskCategory]
    @Environment(\.modelContext) private var modelContext
    
    let onApp: () -> Void

    var body: some View {
        List(categories) { category in
            HStack {
                Text(category.name)
            //                Text(category.colorHex)
            //                Color(hex: category.colorHex)
            }
            .swipeActions(edge: .trailing) {

                // Delete button
                Button(role: .destructive) {
                    modelContext.delete(category)
                } label: {
                    Label("Delete", systemImage: "trash")
                }

            }
        }
        
        Button("Return to Menu") {
            onApp()
        }
    }
}
