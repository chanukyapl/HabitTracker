//
//  HabitTreeEditorView.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

#if os(macOS)

import SwiftUI

struct HabitTreeEditorView: View {

    @ObservedObject private var store = HabitStore.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(store.children(of: nil)) { habit in
                    HabitTreeNodeView(habit: habit)
                }
            }
            .padding()
        }
        .navigationTitle("Edit Habits")
    }
}

#endif
