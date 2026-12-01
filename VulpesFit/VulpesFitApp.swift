import SwiftUI

@main
struct VulpesFitApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .task {
                    if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil {
                        await store.healthKit.requestAuthorizationIfNeeded()
                    }
                }
        }
    }
}
