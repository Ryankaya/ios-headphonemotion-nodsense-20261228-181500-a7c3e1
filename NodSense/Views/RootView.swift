import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            LiveView().tabItem { Label("Live", systemImage: "airpodspro") }
            AnswerView().tabItem { Label("Answer", systemImage: "questionmark.bubble") }
            PostureView().tabItem { Label("Posture", systemImage: "figure.stand") }
        }
    }
}

struct StatusBanner: View {
    let state: ConnectionState

    var body: some View {
        if let (icon, text, color) = content {
            Label(text, systemImage: icon)
                .font(.footnote.weight(.medium))
                .foregroundStyle(color)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private var content: (String, String, Color)? {
        switch state {
        case .unsupported: return ("exclamationmark.triangle", "Headphone motion isn't available on this device. Use a physical iPhone with AirPods Pro, AirPods Max or 3rd-gen AirPods.", .orange)
        case .denied: return ("hand.raised", "Motion access is off. Enable it for NodSense in Settings > Privacy & Security > Motion & Fitness.", .red)
        case .waitingForHeadphones: return ("airpods", "Waiting for headphone motion data. Put your AirPods in your ears, make sure they are the active audio output for this iPhone, and allow Motion & Fitness access if asked.", .orange)
        case .idle, .streaming: return nil
        }
    }
}
