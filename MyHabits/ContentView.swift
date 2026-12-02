import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
        VStack {
            Text("MyHabits")
                .font(.largeTitle)
                .bold()
            
            Text("Get stuff done")
                .font(.subheadline)
            
            Button("Hello World") {
                print("Hello.")
            }
        }
        .foregroundColor(.white)
        .padding()
    }
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
