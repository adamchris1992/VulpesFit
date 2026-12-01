import SwiftUI

@main
struct VulpesFitApp: App {
    @State private var store = LocalStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
