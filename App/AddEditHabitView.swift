//
//  AddEditHabitView.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

import SwiftUI

struct AddEditHabitView: View {

    enum Mode {
        case add(parent: HabitNode?)
        case edit(habit: HabitNode)
    }

    let mode: Mode

    @ObservedObject private var store = HabitStore.shared
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Habit")) {
                    TextField("Habit name", text: $title)
                }
            }
            .navigationTitle(titleText)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: dismiss.callAsFunction)
                }
            }
            .onAppear(perform: configure)
        }
    }

    private var titleText: String {
        switch mode {
        case .add: return "New Habit"
        case .edit: return "Edit Habit"
        }
    }

    private func configure() {
        if case let .edit(habit) = mode {
            title = habit.title
        }
    }

    private func save() {
        switch mode {
        case let .add(parent):
            store.addHabit(title: title, parent: parent)
        case let .edit(habit):
            store.rename(habit, to: title)
        }
        dismiss()
    }
}
