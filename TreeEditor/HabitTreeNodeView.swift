//
//  HabitTreeNodeView.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

#if os(macOS)

import SwiftUI
import UniformTypeIdentifiers


struct HabitTreeNodeView: View {

    let habit: HabitNode

    @ObservedObject private var store = HabitStore.shared
    @State private var isTargeted = false
    @State private var isEditing = false
    @State private var titleDraft: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {

            HStack {
                if isEditing {
                    TextField("Habit", text: $titleDraft, onCommit: commitRename)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 240)
                } else {
                    Text(habit.title)
                        .font(.system(size: 14, weight: .medium))
                        .onTapGesture(count: 2) {
                            beginRename()
                        }
                }

                Spacer()
            }
            .padding(6)
            .background(isTargeted ? Color.accentColor.opacity(0.15) : Color.clear)
            .cornerRadius(6)

            // Drag source
            .onDrag {
                let payload = HabitDragPayload(habitID: habit.id)
                let data = try? JSONEncoder().encode(payload)
                return NSItemProvider(
                    item: data as NSData?,
                    typeIdentifier: UTType.habitNode.identifier
                )
            }

            // Drop target
            .onDrop(
                of: [UTType.habitNode],
                isTargeted: $isTargeted
            ) { providers in
                handleDrop(providers)
            }

            // Children
            ForEach(store.children(of: habit.id)) { child in
                HabitTreeNodeView(habit: child)
                    .padding(.leading, 20)
            }
        }
        .onDeleteCommand {
            store.delete(habit)
        }
    }

    // MARK: - Rename

    private func beginRename() {
        titleDraft = habit.title
        isEditing = true
    }

    private func commitRename() {
        store.rename(habit, to: titleDraft)
        isEditing = false
    }

    // MARK: - Drop Handling

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            provider.loadDataRepresentation(
                forTypeIdentifier: UTType.habitNode.identifier
            ) { data, _ in
                guard
                    let data,
                    let payload = try? JSONDecoder().decode(HabitDragPayload.self, from: data)
                else { return }

                DispatchQueue.main.async {
                    store.reparent(
                        habitID: payload.habitID,
                        newParentID: habit.id
                    )
                }
            }
        }
        return true
    }
}

#endif
