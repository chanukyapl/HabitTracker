//
//  HabitDragPayload.swift
//  HabitFlow
//
//  Created by Chanukya Polaki on 25/12/25.
//

#if os(macOS)

import Foundation
import UniformTypeIdentifiers

/// Payload used for drag & drop between habit nodes
struct HabitDragPayload: Codable {
    let habitID: UUID
}

extension UTType {
    static let habitNode = UTType(exportedAs: "com.habitflow.habitnode")
}

#endif
