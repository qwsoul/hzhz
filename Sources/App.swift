import SwiftUI

@main
struct TestApp: App {
    @State private var count = 0

    var body: some Scene {
        WindowGroup {
            VStack(spacing: 24) {
                Text("Сборка работает! 🚀")
                    .font(.largeTitle)
                    .bold()

                Text("Нажатий: \(count)")
                    .font(.title2)

                Button("Нажми меня") {
                    count += 1
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
    }
}
