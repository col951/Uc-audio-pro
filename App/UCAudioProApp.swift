
import SwiftUI

@main
struct UCAudioProApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {

    var body: some View {
        VStack(spacing: 20) {

            Text("UC AUDIO PRO")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Professional Audio Processing")
                .font(.headline)

            Text("Your sound. Your studio. Your creativity.")
                .multilineTextAlignment(.center)

            Spacer()

            Text("UC Audio Pro is getting ready.")
                .font(.footnote)
        }
        .padding()
    }
}
