import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: QuitStore

    var body: some View {
        Group {
            if store.profile.hasCompletedOnboarding {
                TabView {
                    TodayView()
                        .tabItem {
                            Label("Today", systemImage: "leaf.fill")
                        }

                    BodyRenewalView()
                        .tabItem {
                            Label("Body", systemImage: "heart.fill")
                        }

                    ImpactView()
                        .tabItem {
                            Label("Impact", systemImage: "chart.bar.fill")
                        }

                    SettingsView()
                        .tabItem {
                            Label("Greenhouse", systemImage: "sun.max.fill")
                        }
                }
                .tint(Color("AccentColor"))
            } else {
                OnboardingView()
            }
        }
    }
}
