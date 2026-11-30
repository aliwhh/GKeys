import SwiftUI
import KeyboardCore

struct ContentView: View {
    @State private var sampleInput: String = ""

    private var bundleIdentifier: String {
        Bundle.main.bundleIdentifier ?? "Unavailable"
    }

    private var appVersion: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
        return "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Phase 0 Verification") {
                    LabeledContent("App", value: KeyboardCoreInfo.appDisplayName)
                    LabeledContent("Version", value: appVersion)
                    LabeledContent("Bundle ID", value: bundleIdentifier)
                    LabeledContent("Privacy", value: "100% Offline (Zero Networking)")
                }

                Section("Enable GKeys on iPhone") {
                    Text("1. Open Settings > General > Keyboard > Keyboards.")
                    Text("2. Tap Add New Keyboard... and select GKeys.")
                    Text("3. Tap GKeys and turn on Allow Full Access.")
                }

                Section("Keyboard Test Pad") {
                    TextField("Tap here and switch to GKeys...", text: $sampleInput)
                        .textFieldStyle(.roundedBorder)

                    if !sampleInput.isEmpty {
                        Button("Clear Text") {
                            sampleInput = ""
                        }
                    }
                }
            }
            .navigationTitle("GKeys")
        }
    }
}
