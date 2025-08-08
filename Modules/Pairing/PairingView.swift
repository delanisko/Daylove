import SwiftUI

struct PairingView: View {
    @EnvironmentObject var env: AppEnvironment
    @State private var code: String = ""
    @State private var generated: String? = nil
    @State private var error: String? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Pair your Daylove").font(.title).bold()
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Create pair code").bold()
                        Button("Generate") { Task { await generateCode() } }
                        if let generated { Text("Your code: \(generated)").font(.title2).monospaced() }
                    }
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Join with code").bold()
                        TextField("ABC123", text: $code)
                            .textCase(.uppercase)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                        Button("Join") { Task { await join() } }
                    }
                }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .padding()
        }
    }

    private func generateCode() async {
        do { generated = try await env.pairingService.generatePairCode() } catch { self.error = error.localizedDescription }
    }
    private func join() async {
        do { try await env.pairingService.joinPair(with: code) } catch { self.error = error.localizedDescription }
    }
}