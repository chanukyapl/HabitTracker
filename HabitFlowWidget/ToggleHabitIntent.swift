//import AppIntents

/// AppIntent used by the widget to toggle a habit.
/// This does NOT bypass date-locking or platform rules.
import AppIntents
import Foundation

struct ToggleHabitIntent: AppIntent {

    // REQUIRED by AppIntent protocol (modern Xcode)
    static var title: LocalizedStringResource = "Toggle Habit"

    @Parameter(title: "Habit ID")
    var habitID: String

    // Do not open the app when toggling
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {

        guard let id = UUID(uuidString: habitID) else {
            return .result()
        }

        let today = Calendar.current.startOfDay(for: Date())

        // Intent-safe data mutation
        HabitIntentStore.toggleHabit(id: id, today: today)

        return .result()
    }
}



//struct ToggleHabitIntent: AppIntent {
//
//    static var title: LocalizedStringKey = "Toggle Habit"
//
//    /// Habit identifier passed from the widget button
//    @Parameter(title: "Habit ID")
//    var habitID: String
//
//    /// Prevents the app from opening automatically
//    static var openAppWhenRun: Bool = false
//
//    func perform() async throws -> some IntentResult {
//
//        guard let id = UUID(uuidString: habitID) else {
//            return .result()
//        }
//
//        let store = HabitStore.shared
//        let today = Calendar.current.startOfDay(for: Date())
//
//        // Safe lookup — no force unwraps
//        if let habit = store.habits.first(where: { $0.id == id }) {
//            store.toggle(habit, on: today)
//        }
//
//        return .result()
//    }
//}
