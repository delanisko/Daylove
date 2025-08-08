import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var nickname: String = ""
    @State private var accent: Color = .pink
    @State private var foods: [String] = ["", "", ""]

    var body: some View {
        Form {
            Section(header: Text("Profile")) {
                TextField("Nickname", text: $nickname)
                ColorPicker("Accent", selection: $accent)
            }
            Section(header: Text("Favorite foods")) {
                ForEach(0..<3, id: \.self) { idx in
                    TextField("Food #\(idx+1)", text: Binding(
                        get: { foods[idx] },
                        set: { foods[idx] = $0 }
                    ))
                }
            }
            Section {
                Button("Save") { save() }
            }
        }
        .navigationTitle("Profile")
    }

    private func save() {
        let hex = accent.toHex()
        let profile = UserProfile(uid: env.authService.userId ?? "", nickname: nickname, accentColorHex: hex, favoriteFoods: foods, avatarURL: nil, anniversaryDate: nil, dateMet: nil, birthday: nil)
        Task { try? await env.profileService.update(profile: profile) }
    }
}

private extension Color {
    func toHex() -> String { "#FF2D55" }
}