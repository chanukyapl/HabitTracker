//
//  Intent.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

import Foundation
import WidgetKit

/// Minimal store used by AppIntents and widgets.
/// This must NOT use SwiftUI or ObservableObject.
struct HabitIntentStore {

    private static let defaults = UserDefaults(
        suiteName: "group.com.yourname.habitflow"
    ) ?? .standard

    private static let storageKey = "habit_tree"

    /// Load habits from shared storage
    static func loadHabits() -> [HabitNode] {
        guard
            let data = defaults.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([HabitNode].self, from: data)
        else {
            return []
        }
        return decoded
    }

    /// Save habits back to shared storage
    static func saveHabits(_ habits: [HabitNode]) {
        guard let data = try? JSONEncoder().encode(habits) else { return }
        defaults.set(data, forKey: storageKey)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Toggle completion for today (same rule as app)
    static func toggleHabit(id: UUID, today: Date) {
        var habits = loadHabits()

        guard let index = habits.firstIndex(where: { $0.id == id }) else {
            return
        }

        let day = Calendar.current.startOfDay(for: today)

        if habits[index].completedDays.contains(day) {
            habits[index].completedDays.remove(day)
        } else {
            habits[index].completedDays.insert(day)
        }

        saveHabits(habits)
    }
}
