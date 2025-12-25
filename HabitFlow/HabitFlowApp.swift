import SwiftUI

/// Entry point for the HabitFlow application.
/// This app is designed as a multiplatform SwiftUI app (macOS, iOS, iPadOS, watchOS).
///
///
///
import SwiftUI

@main
struct HabitFlowApp: App {

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                // ✅ URL handling MUST be on a View
                .onOpenURL { url in
                    guard url.scheme == "habitflow" else { return }

                    // For now, just bring app to foreground
                    // Later: route to habit, expand tree, scroll, etc.
                    print("Opened from widget:", url)
                }
        }
        // ✅ Scene-level lifecycle handling is correct here
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                // Trigger a sync whenever the app becomes active
                HabitStore.shared.sync()
            }
        }
    }
}

//@main
//struct HabitFlowApp: App {
//
//    @Environment(\.scenePhase) private var scenePhase
//
//    var body: some Scene {
//        WindowGroup {
//            ContentView()
//        }
//        .onChange(of: scenePhase) { phase in
//            if phase == .active {
//                // Trigger a sync whenever the app becomes active.
//                HabitStore.shared.sync()
//            }
//        }
//        .onOpenURL { url in
//            guard url.scheme == "habitflow" else { return }
//
//            // For now, just bring app to foreground
//            // Later you can route to specific habit, today view, etc.
//            print("Opened from widget:", url)
//        }
//
//    }
//}
