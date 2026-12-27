import SwiftUI
import Combine
import UIKit

struct CravingRescueView: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.dismiss) private var dismiss

    @State private var remainingSeconds: Int = 180
    @State private var elapsedSeconds: Int = 0
    @State private var selectedTrigger: CravingTrigger = .stress
    @State private var isRunning: Bool = true
    @State private var didCelebrate: Bool = false

    private let totalDuration = 180
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let groundingMessages: [String] = [
        "A craving peaks in ~3 minutes and fades whether you use nicotine or not.",
        "Slow exhales activate your vagus nerve and drop heart rate within seconds.",
        "Take a sip of cold water or unclench your jaw and drop your shoulders.",
        "Every craving you ride out rewires your brain—making the next one weaker.",
        "You don't need nicotine. Your brain is just replaying an old habit loop."
    ]

    /// 14-second breathing cycle: 4s Inhale, 4s Hold, 6s Slow Exhale.
    private var breathPhase: (label: String, scale: CGFloat, color: Color) {
        let cyclePos = elapsedSeconds % 14
        if cyclePos < 4 {
            return ("Inhale Slowly", 1.0, Color(red: 0.22, green: 0.65, blue: 0.44))
        } else if cyclePos < 8 {
            return ("Hold Gently", 1.0, Color(red: 0.24, green: 0.56, blue: 0.62))
        } else {
            return ("Exhale Longer", 0.64, Color(red: 0.16, green: 0.42, blue: 0.34))
        }
    }

    private var currentMessage: String {
        groundingMessages[(elapsedSeconds / 25) % groundingMessages.count]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Text("Ride Out the Wave")
                    .font(.title2.weight(.bold))
                    .padding(.top, 8)

                // Animated breathing orb
                ZStack {
                    Circle()
                        .fill(breathPhase.color.opacity(0.16))
                        .frame(width: 210, height: 210)
                        .scaleEffect(breathPhase.scale * 1.08)
                        .animation(.easeInOut(duration: 3.6), value: breathPhase.label)

                    Circle()
                        .fill(breathPhase.color.opacity(0.88))
                        .frame(width: 158, height: 158)
                        .scaleEffect(breathPhase.scale)
                        .animation(.easeInOut(duration: 3.6), value: breathPhase.label)

                    VStack(spacing: 4) {
                        Text(breathPhase.label)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(formatCountdown(remainingSeconds))
                            .font(.title.weight(.bold).monospacedDigit())
                            .foregroundStyle(.white)
                    }
                }
                .frame(height: 220)

                Text(currentMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .frame(minHeight: 44)

                // Trigger selector
                VStack(alignment: .leading, spacing: 10) {
                    Text("What sparked this craving?")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(CravingTrigger.allCases) { trigger in
                                let selected = selectedTrigger == trigger
                                Button {
                                    selectedTrigger = trigger
                                } label: {
                                    Label(trigger.rawValue, systemImage: trigger.systemImage)
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            selected ? Color("AccentColor") : Color(.secondarySystemGroupedBackground),
                                            in: Capsule()
                                        )
                                        .foregroundStyle(selected ? .white : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }

                Spacer()

                VStack(spacing: 10) {
                    Button {
                        logAndFinish()
                    } label: {
                        Label(
                            remainingSeconds == 0 ? "Wave Passed — Log Victory!" : "Craving Passed — I Beat It",
                            systemImage: "checkmark.shield.fill"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        isRunning.toggle()
                    } label: {
                        Text(isRunning ? "Pause Timer" : "Resume Timer")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onReceive(timer) { _ in
                guard isRunning else { return }
                if remainingSeconds > 0 {
                    remainingSeconds -= 1
                    elapsedSeconds += 1
                    let pos = elapsedSeconds % 14
                    if pos == 0 || pos == 4 || pos == 8 {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    }
                } else if !didCelebrate {
                    didCelebrate = true
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
            }
        }
    }

    private func logAndFinish() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        let loggedSeconds = max(1, totalDuration - remainingSeconds)
        store.logCravingDefeated(trigger: selectedTrigger, durationSeconds: loggedSeconds)
        dismiss()
    }

    private func formatCountdown(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
