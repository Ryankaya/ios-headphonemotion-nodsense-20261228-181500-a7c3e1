import SwiftUI

struct LiveView: View {
    @EnvironmentObject var motion: MotionViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    StatusBanner(state: motion.state)
                    head
                    axes
                    gestureChip
                    controls
                }
                .padding()
            }
            .navigationTitle("NodSense")
        }
    }

    private var head: some View {
        let p = motion.relativePose
        return Image(systemName: "person.crop.circle.fill")
            .resizable().scaledToFit()
            .frame(height: 150)
            .foregroundStyle(.tint)
            .rotation3DEffect(.radians(p.pitch), axis: (1, 0, 0), perspective: 0.6)
            .rotation3DEffect(.radians(-p.yaw), axis: (0, 1, 0), perspective: 0.6)
            .rotationEffect(.radians(p.roll))
            .animation(.linear(duration: 0.05), value: p)
            .accessibilityLabel("Head orientation preview")
    }

    private var axes: some View {
        let p = motion.relativePose
        return VStack(spacing: 12) {
            AxisBar(name: "Pitch (nod)", degrees: p.pitchDegrees)
            AxisBar(name: "Yaw (shake)", degrees: wrap(p.yawDegrees))
            AxisBar(name: "Roll (tilt)", degrees: p.rollDegrees)
        }
    }

    private var gestureChip: some View {
        Group {
            if let e = motion.lastGesture {
                Label(e.gesture.title, systemImage: e.gesture.symbol)
                    .font(.headline)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(.tint.opacity(0.15), in: Capsule())
                    .id(e.id)
                    .transition(.scale.combined(with: .opacity))
            } else {
                Text("Nod, shake or tilt your head").foregroundStyle(.secondary)
            }
        }
        .frame(height: 44)
        .animation(.spring(), value: motion.lastGesture)
    }

    private var controls: some View {
        VStack(spacing: 10) {
            Button { motion.toggle() } label: {
                Label(motion.isRunning ? "Stop tracking" : "Start tracking",
                      systemImage: motion.isRunning ? "stop.circle" : "play.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)

            Button { motion.calibrate() } label: {
                Label("Set current position as neutral", systemImage: "scope").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered).controlSize(.large)
            .disabled(motion.state != .streaming)

            Text(motion.diagnostics).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if let msg = motion.errorMessage {
                Text(msg).font(.footnote).foregroundStyle(.red)
            }
        }
    }

    private func wrap(_ d: Double) -> Double {
        var x = d.truncatingRemainder(dividingBy: 360)
        if x > 180 { x -= 360 } else if x < -180 { x += 360 }
        return x
    }
}

struct AxisBar: View {
    let name: String
    let degrees: Double
    private let limit = 60.0

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(name).font(.subheadline)
                Spacer()
                Text(String(format: "%+.0f°", degrees)).font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                let w = geo.size.width
                let frac = max(-1, min(1, degrees / limit))
                ZStack(alignment: .leading) {
                    Capsule().fill(.quaternary)
                    Capsule().fill(.tint)
                        .frame(width: abs(frac) * w / 2)
                        .offset(x: frac >= 0 ? w / 2 : w / 2 - abs(frac) * w / 2)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
    }
}
