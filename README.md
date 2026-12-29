# NodSense

Hands-free interaction through AirPods head tracking, built on **`CMHeadphoneMotionManager`** (Core Motion).

- **Live** – streams pitch / yaw / roll from the headphones, previews head orientation, and recognises gestures (nod, shake, tilt left/right). Set any position as neutral.
- **Answer** – a yes/no deck read aloud into your ears (`AVSpeechSynthesizer`). Nod = yes, shake = no, tilt = skip. Add your own questions; answers are stored locally.
- **Posture** – calibrate a neutral head position, then get a haptic + spoken nudge after 8 s of forward-head slouching. Session history charted with Swift Charts.

## Architecture (MVVM)
- `Models/` – value types (`HeadPose`, `HeadGesture`, `Prompt`, `PostureSession`)
- `Services/` – `HeadMotionService` (Core Motion behind the `HeadMotionProviding` protocol), `GestureDetector` and `PostureAnalyzer` (pure logic), persistence, feedback
- `ViewModels/` – `@MainActor` `ObservableObject`s; `MotionViewModel` owns the stream and publishes poses/gestures via Combine to `AnswerViewModel` and `PostureViewModel`
- `Views/` – SwiftUI rendering only

## Requirements
Physical iPhone + AirPods Pro / AirPods Max / AirPods (3rd gen) or newer. Headphone motion is unavailable in the Simulator; the app shows that state instead of fake data. Needs `NSMotionUsageDescription` (set in `project.yml`).

## Build
```bash
xcodegen generate && open NodSense.xcodeproj
```

## Apple documentation
- [CMHeadphoneMotionManager](https://developer.apple.com/documentation/coremotion/cmheadphonemotionmanager)
- [Core Motion](https://developer.apple.com/documentation/coremotion)
- [AVSpeechSynthesizer](https://developer.apple.com/documentation/avfoundation/avspeechsynthesizer)
- [Swift Charts](https://developer.apple.com/documentation/charts)
