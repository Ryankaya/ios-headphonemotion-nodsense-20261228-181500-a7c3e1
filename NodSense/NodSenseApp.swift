import SwiftUI

@main
struct NodSenseApp: App {
    @StateObject private var motion = MotionViewModel()
    @StateObject private var answers = AnswerViewModel()
    @StateObject private var posture = PostureViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(motion)
                .environmentObject(answers)
                .environmentObject(posture)
                .onAppear {
                    answers.attach(to: motion)
                    posture.attach(to: motion)
                }
        }
    }
}
