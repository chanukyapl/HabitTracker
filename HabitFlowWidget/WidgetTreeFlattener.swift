import Foundation

/// A lightweight, widget-safe representation of a habit.
/// Widgets must NOT use full models or mutate data.
struct WidgetHabitItem: Identifiable {
    let id: UUID
    let title: String
    let depth: Int
    let isCompletedToday: Bool
}

/// Utility to flatten the habit tree for widget display.
/// This is PURE and READ-ONLY.
struct WidgetTreeFlattener {

    static func flatten(
        habits: [HabitNode],
        parentID: UUID? = nil,
        depth: Int = 0,
        today: Date = Calendar.current.startOfDay(for: Date())
    ) -> [WidgetHabitItem] {

        habits
            // Select children of the given parent
            .filter { $0.parentID == parentID }
            .sorted { $0.sortOrder < $1.sortOrder }
            .flatMap { habit in

                let item = WidgetHabitItem(
                    id: habit.id,
                    title: habit.title,
                    depth: depth,
                    isCompletedToday: habit.completedDays.contains(today)
                )

                // Recursively append children
                return [item] + flatten(
                    habits: habits,
                    parentID: habit.id,
                    depth: depth + 1,
                    today: today
                )
            }
    }
}
