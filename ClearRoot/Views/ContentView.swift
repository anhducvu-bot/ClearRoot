import SwiftUI

enum AppTab: Hashable {
    case home
    case garden
    case body
    case impact
}

struct ContentView: View {
    @EnvironmentObject private var store: QuitStore
    @State private var selectedTab: AppTab = .home

    var body: some View {
        ZStack {
            if store.profile.hasCompletedOnboarding {
                TabView(selection: $selectedTab) {
                    TodayView(selectedTab: $selectedTab)
                        .tabItem {
                            Label("Today", systemImage: "house.fill")
                        }
                        .tag(AppTab.home)

                    SettingsView()
                        .tabItem {
                            Label("Garden", systemImage: "leaf.fill")
                        }
                        .tag(AppTab.garden)

                    BodyRenewalView()
                        .tabItem {
                            Label("Body", systemImage: "heart.fill")
                        }
                        .tag(AppTab.body)

                    ImpactView()
                        .tabItem {
                            Label("Impact", systemImage: "chart.bar.fill")
                        }
                        .tag(AppTab.impact)
                }
                .tint(CRTheme.emerald)
            } else {
                OnboardingView()
            }

            // Full-screen Robinhood-style pixel fireworks overlay across both Duo displays
            PixelFireworksOverlay(burstID: store.fireworksBurstID)
                .ignoresSafeArea()

            // Celebratory toast banner
            if let message = store.toastMessage {
                VStack {
                    Text(message)
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(CRTheme.emerald, in: Capsule())
                        .shadow(color: .black.opacity(0.22), radius: 10, y: 4)
                        .padding(.top, 12)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(response: 0.35, dampingFraction: 0.78), value: store.toastMessage)
                .allowsHitTesting(false)
            }
        }
    }
}
