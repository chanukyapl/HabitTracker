import Foundation

/// Computes streaks from completedDays.
/// Streaks are derived data and never stored.
struct StreakEngine {

    static func currentStreak(for days: Set<Date>) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let sorted = days.map { calendar.startOfDay(for: $0) }.sorted(by: >)

        var streak = 0
        var expected = today

        for day in sorted {
            if day == expected {
                streak += 1
                expected = calendar.date(byAdding: .day, value: -1, to: expected)!
            } else {
                break
            }
        }
        return streak
    }
}
