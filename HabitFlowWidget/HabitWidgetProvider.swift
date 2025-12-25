
import WidgetKit
import Foundation

/// Timeline entry for the widget
struct HabitWidgetEntry: TimelineEntry {
    let date: Date
    let habits: [HabitNode]
}

/// Widget timeline provider
/// IMPORTANT:
/// - Widgets must NOT use HabitStore
/// - Widgets must ONLY read from shared storage
struct HabitWidgetProvider: TimelineProvider {

    func placeholder(in context: Context) -> HabitWidgetEntry {
        HabitWidgetEntry(
            date: Date(),
            habits: HabitIntentStore.loadHabits()
        )
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (HabitWidgetEntry) -> Void
    ) {
        completion(
            HabitWidgetEntry(
                date: Date(),
                habits: HabitIntentStore.loadHabits()
            )
        )
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (Timeline<HabitWidgetEntry>) -> Void
    ) {
        let entry = HabitWidgetEntry(
            date: Date(),
            habits: HabitIntentStore.loadHabits()
        )

        // Widget refresh policy:
        // - Not too frequent (battery safe)
        // - Updates immediately when data changes (via WidgetCenter reload)
        let timeline = Timeline(
            entries: [entry],
            policy: .after(Date().addingTimeInterval(15 * 60)) // 15 minutes
        )

        completion(timeline)
    }
}


////
////  HabitWidgetProvider.swift
////  HabitFlow
////
////  Created by Chanukya Polaki on 25/12/25.
////
//
//import WidgetKit
//
///// Timeline entry for the widget
//struct HabitWidgetEntry: TimelineEntry {
//    let date: Date
//    let habits: [HabitNode]
//}
//
///// Offline-first widget provider
//struct HabitWidgetProvider: TimelineProvider {
//
//    func placeholder(in context: Context) -> HabitWidgetEntry {
//        HabitWidgetEntry(
//            date: Date(),
//            habits: HabitStore.shared.habits
//        )
//    }
//
//    func getSnapshot(
//        in context: Context,
//        completion: @escaping (HabitWidgetEntry) -> Void
//    ) {
//        completion(
//            HabitWidgetEntry(
//                date: Date(),
//                habits: HabitStore.shared.habits
//            )
//        )
//    }
//
//    func getTimeline(
//        in context: Context,
//        completion: @escaping (Timeline<HabitWidgetEntry>) -> Void
//    ) {
//        let entry = HabitWidgetEntry(
//            date: Date(),
//            habits: HabitStore.shared.habits
//        )
//
//        // Refresh every 15 minutes (Apple-friendly)
//        let timeline = Timeline(
//            entries: [entry],
//            policy: .after(Date().addingTimeInterval(900))
//        )
//
//        completion(timeline)
//    }
//}
