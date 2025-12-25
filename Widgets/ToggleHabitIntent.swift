import AppIntents

/// AppIntent used by the widget to toggle a habit.
/// This does NOT bypass date-locking or platform rules.
struct ToggleHabitIntent: AppIntent {

    static var title: LocalizedStringKey = "Toggle Habit"

    /// Habit identifier passed from the widget button
    @Parameter(title: "Habit ID")
    var habitID: String

    /// Prevents the app from opening automatically
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {

        guard let id = UUID(uuidString: habitID) else {
            return .result()
        }

        let store = HabitStore.shared
        let today = Calendar.current.startOfDay(for: Date())

        // Safe lookup — no force unwraps
        if let habit = store.habits.first(where: { $0.id == id }) {
            store.toggle(habit, on: today)
        }

        return .result()
    }
}
