//
//  HabitWidgetProvider.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

import WidgetKit

/// Timeline entry for the widget
struct HabitWidgetEntry: TimelineEntry {
    let date: Date
    let habits: [HabitNode]
}

/// Offline-first widget provider
struct HabitWidgetProvider: TimelineProvider {

    func placeholder(in context: Context) -> HabitWidgetEntry {
        HabitWidgetEntry(
            date: Date(),
            habits: HabitStore.shared.habits
        )
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (HabitWidgetEntry) -> Void
    ) {
        completion(
            HabitWidgetEntry(
                date: Date(),
                habits: HabitStore.shared.habits
            )
        )
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (Timeline<HabitWidgetEntry>) -> Void
    ) {
        let entry = HabitWidgetEntry(
            date: Date(),
            habits: HabitStore.shared.habits
        )

        // Refresh every 15 minutes (Apple-friendly)
        let timeline = Timeline(
            entries: [entry],
            policy: .after(Date().addingTimeInterval(900))
        )

        completion(timeline)
    }
}
