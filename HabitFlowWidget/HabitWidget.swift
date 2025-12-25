//
//  HabitWidget.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

import WidgetKit
import SwiftUI

@main
struct HabitWidget: Widget {

    let kind = "HabitWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: HabitWidgetProvider()
        ) { entry in
            HabitWidgetView(entry: entry)
            // 🔑 REQUIRED: WidgetKit must see this at the root
                            .containerBackground(.background, for: .widget)

                            // 🔑 REQUIRED: defines what happens on widget click
                            .widgetURL(URL(string: "habitflow://open"))

        }
        .configurationDisplayName("Habits Today")
        .description("Quickly track your daily habits.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium
        ])
    }
}
