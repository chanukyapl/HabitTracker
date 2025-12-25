import Combine
import WidgetKit

/// HabitStore is the SINGLE source of truth for the entire app.
/// - Offline-first (App Group UserDefaults)
/// - Tree-aware
/// - Widget-safe
/// - CloudKit-ready (disabled for now)
@MainActor
final class HabitStore: ObservableObject {

    // MARK: - Singleton

    static let shared = HabitStore()

    // MARK: - Published State

    @Published private(set) var habits: [HabitNode] = []

    // MARK: - Persistence

    private let defaults: UserDefaults = {
        // App Group may not exist on first run → fall back safely
        UserDefaults(suiteName: "group.com.yourname.habitflow") ?? .standard
    }()

    private let storageKey = "habit_tree"

    private init() {
        load()
    }

    // MARK: - Load / Save

    func load() {
        guard
            let data = defaults.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([HabitNode].self, from: data)
        else {
            // First launch → seed sample data
            habits = Self.sampleHabits()
            save()
            return
        }

        habits = decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(habits) else { return }
        defaults.set(data, forKey: storageKey)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Tree Helpers

    func children(of parentID: UUID?) -> [HabitNode] {
        habits
            .filter { $0.parentID == parentID }
            .sorted { $0.sortOrder < $1.sortOrder }
    }

    // MARK: - Habit Creation

    func addHabit(title: String, parent: HabitNode?) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let siblings = habits.filter { $0.parentID == parent?.id }
        let nextOrder = (siblings.map(\.sortOrder).max() ?? -1) + 1

        let newHabit = HabitNode(
            id: UUID(),
            title: trimmed,
            parentID: parent?.id,
            createdAt: Date(),
            completedDays: [],
            sortOrder: nextOrder
        )

        habits.append(newHabit)
        save()
    }

    // MARK: - Completion (Date-Locked)

    func toggle(_ habit: HabitNode, on date: Date) {
        guard let index = habits.firstIndex(of: habit) else { return }

        let day = Calendar.current.startOfDay(for: date)
        let today = Calendar.current.startOfDay(for: Date())

        // Only allow toggling for today
        guard day == today else { return }

        if habits[index].completedDays.contains(day) {
            habits[index].completedDays.remove(day)
        } else {
            habits[index].completedDays.insert(day)
        }

        save()
    }

    // MARK: - Rename (All Platforms)

    func rename(_ habit: HabitNode, to newTitle: String) {
        let trimmed = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard
            !trimmed.isEmpty,
            let index = habits.firstIndex(of: habit)
        else { return }

        habits[index].title = trimmed
        save()
    }

    // MARK: - macOS-Only Structural Editing

    #if os(macOS)

    func delete(_ habit: HabitNode) {
        let idsToDelete = collectDescendants(of: habit.id)
        habits.removeAll { idsToDelete.contains($0.id) }
        save()
    }

    func reparent(habitID: UUID, newParentID: UUID?) {
        guard
            habitID != newParentID,
            !createsCycle(habitID: habitID, newParentID: newParentID),
            let index = habits.firstIndex(where: { $0.id == habitID })
        else { return }

        habits[index].parentID = newParentID
        normalizeSortOrder(for: newParentID)
        save()
    }

    private func normalizeSortOrder(for parentID: UUID?) {
        let siblings = habits
            .filter { $0.parentID == parentID }
            .sorted { $0.sortOrder < $1.sortOrder }

        for (i, habit) in siblings.enumerated() {
            if let index = habits.firstIndex(of: habit) {
                habits[index].sortOrder = i
            }
        }
    }

    private func createsCycle(habitID: UUID, newParentID: UUID?) -> Bool {
        var current = newParentID
        while let id = current {
            if id == habitID { return true }
            current = habits.first(where: { $0.id == id })?.parentID
        }
        return false
    }

    private func collectDescendants(of id: UUID) -> Set<UUID> {
        var result: Set<UUID> = [id]
        let children = habits.filter { $0.parentID == id }
        for child in children {
            result.formUnion(collectDescendants(of: child.id))
        }
        return result
    }

    #endif

    // MARK: - CloudKit Sync (Disabled for Now)

    func sync() {
        // Intentionally disabled until CloudKit is re-enabled safely
        // See previous steps before turning this back on
    }

    // MARK: - Sample Data

    private static func sampleHabits() -> [HabitNode] {
        let now = Date()

        let health = HabitNode(
            id: UUID(),
            title: "Health",
            parentID: nil,
            createdAt: now,
            completedDays: [],
            sortOrder: 0
        )

        let exercise = HabitNode(
            id: UUID(),
            title: "Exercise",
            parentID: health.id,
            createdAt: now,
            completedDays: [],
            sortOrder: 0
        )

        let reading = HabitNode(
            id: UUID(),
            title: "Reading",
            parentID: nil,
            createdAt: now,
            completedDays: [],
            sortOrder: 1
        )

        return [health, exercise, reading]
    }
}
//
//
//
//
//
////import Foundation?
////import SwiftUI
//import Combine
//import WidgetKit
//
///// HabitStore is the single source of truth.
///// - Offline-first (App Group UserDefaults)
///// - Widgets and Watch read from the same store
///// - CloudKit only mirrors this data
//@MainActor
//final class HabitStore: ObservableObject {
//
//    static let shared = HabitStore()
//
//    @Published private(set) var habits: [HabitNode] = []
//
//    private let defaults = UserDefaults(
//        suiteName: "group.com.yourname.habitflow"
//    )!
//
//    private let storageKey = "habit_tree"
//
//    private init() {
//        load()
//    }
//
//    // MARK: - Persistence
//
//    func load() {
//        guard let data = defaults.data(forKey: storageKey),
//              let decoded = try? JSONDecoder().decode([HabitNode].self, from: data)
//        else {
//            habits = Self.sampleHabits()
//            save()
//            return
//        }
//        habits = decoded
//    }
//
//    func save() {
//        guard let data = try? JSONEncoder().encode(habits) else { return }
//        defaults.set(data, forKey: storageKey)
//        WidgetCenter.shared.reloadAllTimelines()
//    }
//
//    // MARK: - Tree Helpers
//
//    func children(of parentID: UUID?) -> [HabitNode] {
//        habits
//            .filter { $0.parentID == parentID }
//            .sorted { $0.sortOrder < $1.sortOrder }
//    }
//
//    // MARK: - Business Rules
//
//    func canEditTodayOnMac() -> Bool {
//        #if os(macOS)
//        return true
//        #else
//        return false
//        #endif
//    }
//
//    func toggle(_ habit: HabitNode, on date: Date) {
//        guard let index = habits.firstIndex(of: habit),
//              canEditTodayOnMac()
//        else { return }
//
//        let day = Calendar.current.startOfDay(for: date)
//
//        if habits[index].completedDays.contains(day) {
//            habits[index].completedDays.remove(day)
//        } else {
//            habits[index].completedDays.insert(day)
//        }
//
//        save()
//    }
//
//    // MARK: - Sync
//
//    func sync() {
////        Task {
////            let remote = await CloudKitSync.shared.pull()
////            let merged = HabitMerger.merge(local: habits, remote: remote)
////            habits = merged
////            save()
////            await CloudKitSync.shared.push(habits: habits)
////        }
//        return
//    }
//    
//    
//    private static func sampleHabits() -> [HabitNode] {
//        let now = Date()
//
//        let health = HabitNode(
//            id: UUID(),
//            title: "Health",
//            parentID: nil,
//            createdAt: now,
//            completedDays: [],
//            sortOrder: 0
//        )
//
//        let exercise = HabitNode(
//            id: UUID(),
//            title: "Exercise",
//            parentID: health.id,
//            createdAt: now,
//            completedDays: [],
//            sortOrder: 0
//        )
//
//        let reading = HabitNode(
//            id: UUID(),
//            title: "Reading",
//            parentID: nil,
//            createdAt: now,
//            completedDays: [],
//            sortOrder: 1
//        )
//
//        return [health, exercise, reading]
//    }
//    func addHabit(title: String, parent: HabitNode?) {
//        let trimmed = title.trimmingCharacters(in: .whitespaces)
//        guard !trimmed.isEmpty else { return }
//
//        let siblings = habits.filter { $0.parentID == parent?.id }
//        let order = (siblings.map(\.sortOrder).max() ?? -1) + 1
//
//        let newHabit = HabitNode(
//            id: UUID(),
//            title: trimmed,
//            parentID: parent?.id,
//            createdAt: Date(),
//            completedDays: [],
//            sortOrder: order
//        )
//
//        habits.append(newHabit)
//        save()
//    }
//
//#if os(macOS)
//
//func rename(_ habit: HabitNode, to newTitle: String) {
//    guard let index = habits.firstIndex(of: habit),
//          !newTitle.trimmingCharacters(in: .whitespaces).isEmpty
//    else { return }
//
//    habits[index].title = newTitle
//    save()
//}
//
//func delete(_ habit: HabitNode) {
//    // Remove habit and all descendants
//    let idsToDelete = collectDescendants(of: habit.id)
//    habits.removeAll { idsToDelete.contains($0.id) }
//    save()
//}
//
//private func collectDescendants(of id: UUID) -> Set<UUID> {
//    var result: Set<UUID> = [id]
//    let children = habits.filter { $0.parentID == id }
//    for child in children {
//        result.formUnion(collectDescendants(of: child.id))
//    }
//    return result
//}
//
//func reparent(habitID: UUID, newParentID: UUID?) {
//    guard
//        habitID != newParentID,
//        !createsCycle(habitID: habitID, newParentID: newParentID),
//        let index = habits.firstIndex(where: { $0.id == habitID })
//    else { return }
//
//    habits[index].parentID = newParentID
//    normalizeSortOrder(for: newParentID)
//    save()
//}
//
//private func createsCycle(habitID: UUID, newParentID: UUID?) -> Bool {
//    var current = newParentID
//    while let id = current {
//        if id == habitID { return true }
//        current = habits.first(where: { $0.id == id })?.parentID
//    }
//    return false
//}
//
//private func normalizeSortOrder(for parentID: UUID?) {
//    let siblings = habits
//        .filter { $0.parentID == parentID }
//        .sorted { $0.sortOrder < $1.sortOrder }
//
//    for (i, habit) in siblings.enumerated() {
//        if let index = habits.firstIndex(of: habit) {
//            habits[index].sortOrder = i
//        }
//    }
//}
//
//#endif
//
//}
