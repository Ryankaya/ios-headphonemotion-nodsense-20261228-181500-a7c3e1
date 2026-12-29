import SwiftUI

struct AnswerView: View {
    @EnvironmentObject var motion: MotionViewModel
    @EnvironmentObject var vm: AnswerViewModel
    @State private var showEditor = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    StatusBanner(state: motion.state)
                    card
                    HStack(spacing: 12) {
                        legend("Nod", "Yes", "hand.thumbsup.fill", .green)
                        legend("Shake", "No", "hand.thumbsdown.fill", .red)
                        legend("Tilt", "Skip", "forward.fill", .gray)
                    }
                    manualButtons
                    tally
                }
                .padding()
            }
            .navigationTitle("Answer")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showEditor = true } label: { Image(systemName: "list.bullet") }
                        .accessibilityLabel("Edit questions")
                }
            }
            .sheet(isPresented: $showEditor) { PromptEditor() }
            .onChange(of: motion.state) { vm.setListening($0 == .streaming) }
            .onDisappear { vm.setListening(false) }
        }
    }

    private var card: some View {
        VStack(spacing: 14) {
            Text(vm.current?.text ?? "Add a question to begin")
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 120)
            if let f = vm.flash {
                Text(f == .yes ? "Yes" : f == .no ? "No" : "Skipped")
                    .font(.headline)
                    .foregroundStyle(f == .yes ? .green : f == .no ? .red : .secondary)
                    .transition(.opacity)
            } else {
                Text(motion.state == .streaming ? "Listening for your head…" : "Start tracking on the Live tab")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .animation(.easeInOut, value: vm.flash)
    }

    private func legend(_ gesture: String, _ meaning: String, _ icon: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(color)
            Text(gesture).font(.caption.weight(.semibold))
            Text(meaning).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
    }

    private var manualButtons: some View {
        HStack {
            Button("No") { vm.answer(.no) }.buttonStyle(.bordered).tint(.red)
            Button("Skip") { vm.answer(.skipped) }.buttonStyle(.bordered)
            Button("Yes") { vm.answer(.yes) }.buttonStyle(.bordered).tint(.green)
        }
        .controlSize(.large)
        .disabled(vm.current == nil)
    }

    private var tally: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Recent answers").font(.headline)
                Spacer()
                Text("\(vm.yesCount) yes · \(vm.noCount) no").font(.footnote).foregroundStyle(.secondary)
                if !vm.history.isEmpty { Button("Clear", role: .destructive) { vm.clearHistory() }.font(.footnote) }
            }
            ForEach(vm.history.prefix(8)) { r in
                HStack {
                    Image(systemName: r.answer == .yes ? "checkmark.circle.fill" : r.answer == .no ? "xmark.circle.fill" : "minus.circle")
                        .foregroundStyle(r.answer == .yes ? .green : r.answer == .no ? .red : .secondary)
                    Text(r.prompt).font(.subheadline).lineLimit(2)
                    Spacer()
                    Text(r.date, style: .time).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PromptEditor: View {
    @EnvironmentObject var vm: AnswerViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Read questions aloud", isOn: $vm.speaksPrompts)
                }
                Section("Add a question") {
                    HStack {
                        TextField("e.g. Ready to leave?", text: $vm.newPromptText).submitLabel(.done).onSubmit(vm.addPrompt)
                        Button("Add", action: vm.addPrompt).disabled(vm.newPromptText.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                Section("Questions") {
                    ForEach(vm.prompts) { p in
                        Text(p.text).foregroundStyle(p.isCustom ? .primary : .secondary)
                    }
                    .onDelete(perform: vm.deletePrompts)
                }
            }
            .navigationTitle("Questions")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
