import SwiftUI

struct HomeView: View {
    @EnvironmentObject var env: AppEnvironment
    @StateObject private var viewModel: HomeViewModel

    init() {
        _viewModel = StateObject(wrappedValue: HomeViewModel(moodService: AppEnvironment.mock().moodService, kissService: AppEnvironment.mock().kissService))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                BentoGrid {
                    [
                        AnyView(KissCard(sendAction: viewModel.sendKiss)),
                        AnyView(MoodCard(myMood: $viewModel.myMood, partnerMood: $viewModel.partnerMood, setMood: viewModel.setMood)),
                        AnyView(NavigationLink(destination: PlannerListView()) { PlannerCardCompact() }.buttonStyle(.plain)),
                        AnyView(NavigationLink(destination: ProfileView()) { ProfileCardCompact() }.buttonStyle(.plain)),
                        AnyView(NavigationLink(destination: SettingsView()) { SettingsCardCompact() }.buttonStyle(.plain))
                    ]
                }
            }
            .navigationTitle("Daylove")
        }
        .onAppear {
            // Rebind with live services when env is available
            let vm = HomeViewModel(moodService: env.moodService, kissService: env.kissService)
            _viewModel.wrappedValue = vm
        }
    }
}

private struct KissCard: View {
    let sendAction: () -> Void
    @State private var isSending = false
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Send Kiss").font(.headline)
                Button(action: {
                    isSending = true
                    sendAction()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { isSending = false }
                }) {
                    HStack { Text("Kiss 💋").bold(); Spacer() }
                        .padding()
                        .background(DesignSystem.accentGradient)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .disabled(isSending)
            }
        }
    }
}

private struct MoodCard: View {
    @Binding var myMood: MoodType?
    @Binding var partnerMood: MoodType?
    let setMood: (MoodType) -> Void

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Mood").font(.headline)
                HStack {
                    ForEach(MoodType.allCases, id: \.self) { mood in
                        Button(action: { setMood(mood) }) {
                            Text(label(for: mood))
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background((myMood == mood) ? DesignSystem.accentGradient : .thinMaterial)
                                .clipShape(Capsule())
                                .foregroundStyle((myMood == mood) ? .white : .primary)
                        }
                    }
                }
                HStack {
                    Text("You: \(label(for: myMood))")
                    Spacer()
                    Text("Partner: \(label(for: partnerMood))")
                }.font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }

    private func label(for mood: MoodType?) -> String {
        guard let mood else { return "—" }
        return label(for: mood)
    }
    private func label(for mood: MoodType) -> String {
        switch mood {
        case .love: return "LOVE"
        case .happy: return "HAPPY"
        case .neutral: return "NEUTRAL"
        case .angry: return "ANGRY"
        }
    }
}

private struct PlannerCardCompact: View {
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Planner").font(.headline)
                Text("Open shared plans").font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

private struct ProfileCardCompact: View {
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Profile").font(.headline)
                Text("Edit nickname & accent").font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

private struct SettingsCardCompact: View {
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Settings").font(.headline)
                Text("Notifications & account").font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}