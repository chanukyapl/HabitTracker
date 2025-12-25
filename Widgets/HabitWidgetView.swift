//
//  HabitWidgetView.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

import SwiftUI

struct HabitWidgetView: View {

    let entry: HabitWidgetEntry

    /// Flattened list, limited for widget size
    private var items: [WidgetHabitItem] {
        WidgetTreeFlattener
            .flatten(habits: entry.habits)
            .prefix(5)
            .map { $0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            Text("Today")
                .font(.headline)

            ForEach(items) { item in
                HabitWidgetRow(item: item)
            }

            Spacer()
        }
        .padding()
    }
}

/// Single row inside the widget
struct HabitWidgetRow: View {

    let item: WidgetHabitItem

    var body: some View {
        HStack(spacing: 6) {

            // Toggle button (App Intent)
            Button(
                intent: ToggleHabitIntent(
                    habitID: item.id.uuidString
                )
            ) {
                Image(
                    systemName: item.isCompletedToday
                        ? "checkmark.circle.fill"
                        : "circle"
                )
            }
            .buttonStyle(.plain)

            // Title with depth indentation
            Text(item.title)
                .font(.system(size: 13))
                .lineLimit(1)
                .padding(.leading, CGFloat(item.depth * 8))

            Spacer()
        }
    }
}
