import Charts
import SwiftUI

struct PostureView: View {
    @EnvironmentObject var motion: MotionViewModel
    @EnvironmentObject var vm: PostureViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    StatusBanner(state: motion.state)
                    gauge
                    stats
                    controls
                    history
                }
                .padding()
            }
            .navigationTitle("Posture")
        }
    }

    private var color: Color {
        switch vm.state { case .good: return .green; case .warning: return .orange; case .slouching: return .red }
    }

    private var gauge: some View {
        ZStack {
            Circle().stroke(.quaternary, lineWidth: 16)
            Circle().trim(from: 0, to: min(1, max(0, vm.droopDegrees / 40)))
                .stroke(color, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.15), value: vm.droopDegrees)
            VStack {
                Text(vm.isCoaching ? String(format: "%.0f°", max(0, vm.droopDegrees)) : "–")
                    .font(.system(size: 44, weight: .bold, design: .rounded)).monospacedDigit()
                Text(vm.isCoaching ? label : "Not coaching").font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .frame(width: 200, height: 200)
        .accessibilityElement(children: .combine)
    }

    private var label: String {
        switch vm.state { case .good: return "Good posture"; case .warning: return "Drifting forward"; case .slouching: return "Slouching" }
    }

    private var stats: some View {
        HStack {
            stat("Time", format(vm.elapsed))
            stat("Good", "\(Int(vm.goodRatio * 100))%")
            stat("Nudges", "\(vm.alerts)")
        }
    }

    private func stat(_ t: String, _ v: String) -> some View {
        VStack { Text(v).font(.title3.bold().monospacedDigit()); Text(t).font(.caption).foregroundStyle(.secondary) }
            .frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var controls: some View {
        VStack(spacing: 10) {
            Button {
                vm.isCoaching ? vm.stopCoaching() : vm.startCoaching()
            } label: {
                Label(vm.isCoaching ? "Finish session" : "Start coaching", systemImage: vm.isCoaching ? "stop.circle" : "figure.stand")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)

            if vm.isCoaching {
                Button { vm.recalibrate() } label: { Label("Recalibrate: sit tall, look ahead", systemImage: "scope").frame(maxWidth: .infinity) }
                    .buttonStyle(.bordered).controlSize(.large)
            } else {
                Text("Sit tall and look straight ahead when you start. NodSense takes that as neutral and nudges you through your headphones after 8 seconds of slouching.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent sessions").font(.headline)
            if vm.sessions.isEmpty {
                Text("Finished sessions appear here.").font(.footnote).foregroundStyle(.secondary)
            } else {
                Chart(vm.sessions.prefix(10).reversed()) { s in
                    BarMark(x: .value("Session", s.start, unit: .minute), y: .value("Good %", s.goodRatio * 100))
                        .foregroundStyle(.green)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 140)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func format(_ t: TimeInterval) -> String {
        String(format: "%d:%02d", Int(t) / 60, Int(t) % 60)
    }
}
