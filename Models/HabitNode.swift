import Foundation

/// HabitNode represents a single habit in a tree hierarchy.
/// - parentID == nil indicates a root habit.
/// - completedDays stores normalized startOfDay dates.
struct HabitNode: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var parentID: UUID?
    var createdAt: Date
    var completedDays: Set<Date>
    var sortOrder: Int
}
