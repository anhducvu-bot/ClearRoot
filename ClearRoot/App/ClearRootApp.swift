import SwiftUI

@main
struct ClearRootApp: App {
    @StateObject private var store = QuitStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
