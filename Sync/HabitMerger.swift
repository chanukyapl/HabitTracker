//
//  HabitMerger.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

import Foundation

/// HabitMerger is responsible for resolving conflicts between
/// local (offline) data and CloudKit data.
///
/// Rules:
/// - Local data is authoritative
/// - completedDays are UNIONED (never removed)
/// - Tree structure is preserved
/// - No destructive deletes
struct HabitMerger {

    static func merge(
        local: [HabitNode],
        remote: [HabitNode]
    ) -> [HabitNode] {

        // Index local habits by ID
        var merged: [UUID: HabitNode] = Dictionary(
            uniqueKeysWithValues: local.map { ($0.id, $0) }
        )

        // Merge in remote habits
        for remoteHabit in remote {
            if let localHabit = merged[remoteHabit.id] {
                merged[remoteHabit.id] = merge(localHabit, remoteHabit)
            } else {
                // Remote habit does not exist locally → add it
                merged[remoteHabit.id] = remoteHabit
            }
        }

        return Array(merged.values)
    }

    /// Merge two versions of the same habit safely
    private static func merge(
        _ local: HabitNode,
        _ remote: HabitNode
    ) -> HabitNode {

        HabitNode(
            id: local.id,
            title: local.title,               // local wins for metadata
            parentID: local.parentID,
            createdAt: min(local.createdAt, remote.createdAt),
            completedDays: local.completedDays.union(remote.completedDays),
            sortOrder: local.sortOrder
        )
    }
}
