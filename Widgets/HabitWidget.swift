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
        }
        .configurationDisplayName("Habits Today")
        .description("Quickly track your daily habits.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium
        ])
    }
}
