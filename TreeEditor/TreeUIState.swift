//
//  TreeUIState.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

import Foundation
import Combine

/// UI-only state for tree expansion.
/// This must never be synced or persisted.
final class TreeUIState: ObservableObject {
    @Published var expanded: Set<UUID> = []

    func isExpanded(_ id: UUID) -> Bool {
        expanded.contains(id)
    }

    func toggle(_ id: UUID) {
        if expanded.contains(id) {
            expanded.remove(id)
        } else {
            expanded.insert(id)
        }
    }
}
