import SwiftUI

extension Notification.Name {
    static let addChildHabit = Notification.Name("addChildHabit")
    static let editHabit = Notification.Name("editHabit")
}


struct HabitTreeView: View {

    // MARK: - Inputs

    let parentID: UUID?
    let depth: Int
    let searchText: String

    // MARK: - Dependencies

    @ObservedObject private var store: HabitStore
    @ObservedObject private var uiState: TreeUIState

    // MARK: - Explicit Initializer (Fixes the Error)

    init(
        parentID: UUID?,
        depth: Int,
        uiState: TreeUIState,
        searchText: String
    ) {
        self.parentID = parentID
        self.depth = depth
        self.uiState = uiState
        self.searchText = searchText
        self.store = HabitStore.shared
    }

    // MARK: - View

    var body: some View {
        ForEach(filteredChildren) { habit in
            VStack(alignment: .leading, spacing: 4) {

                HabitRow(
                    habit: habit,
                    depth: depth,
                    isExpanded: uiState.isExpanded(habit.id),
                    toggleExpand: {
                        uiState.toggle(habit.id)
                    }
                )

                if uiState.isExpanded(habit.id) {
                    HabitTreeView(
                        parentID: habit.id,
                        depth: depth + 1,
                        uiState: uiState,
                        searchText: searchText
                    )
                }
            }
        }
    }

    // MARK: - Filtering Logic

    private var filteredChildren: [HabitNode] {
        let children = store.children(of: parentID)

        guard !searchText.isEmpty else { return children }

        return children.filter { habit in
            habit.title.localizedCaseInsensitiveContains(searchText) ||
            hasMatchingDescendant(habit)
        }
    }

    private func hasMatchingDescendant(_ habit: HabitNode) -> Bool {
        let children = store.children(of: habit.id)
        return children.contains {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            hasMatchingDescendant($0)
        }
    }
}

//
//struct HabitTreeView: View {
//
//    let parentID: UUID?
//    let depth: Int
//
//    @ObservedObject private var store = HabitStore.shared
//    @ObservedObject private var uiState: TreeUIState
//    let searchText: String
//
//    var body: some View {
//        ForEach(filteredChildren) { habit in
//            VStack(alignment: .leading, spacing: 4) {
//
//                HabitRow(
//                    habit: habit,
//                    depth: depth,
//                    isExpanded: uiState.isExpanded(habit.id),
//                    toggleExpand: {
//                        uiState.toggle(habit.id)
//                    }
//                )
//
//                if uiState.isExpanded(habit.id) {
//                    HabitTreeView(
//                        parentID: habit.id,
//                        depth: depth + 1,
//                        uiState: uiState,
//                        searchText: searchText
//                    )
//                }
//            }
//        }
//    }
//
//    private var filteredChildren: [HabitNode] {
//        let children = store.children(of: parentID)
//
//        guard !searchText.isEmpty else { return children }
//
//        return children.filter { habit in
//            habit.title.localizedCaseInsensitiveContains(searchText) ||
//            hasMatchingDescendant(habit)
//        }
//    }
//
//    private func hasMatchingDescendant(_ habit: HabitNode) -> Bool {
//        let children = store.children(of: habit.id)
//        return children.contains {
//            $0.title.localizedCaseInsensitiveContains(searchText) ||
//            hasMatchingDescendant($0)
//        }
//    }
//}

struct HabitRow: View {

    let habit: HabitNode
    let depth: Int
    let isExpanded: Bool
    let toggleExpand: () -> Void

    private var indent: CGFloat {
        CGFloat(depth) * 16
    }

    private var fontWeight: Font.Weight {
        depth == 0 ? .semibold : .regular
    }

    private var textColor: Color {
        depth <= 1 ? .primary : .secondary
    }

    var body: some View {
        HStack(spacing: 6) {

            // Expand / collapse indicator
            Button(action: toggleExpand) {
                Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                    .font(.system(size: 12))
                    .opacity(0.7)
            }
            .buttonStyle(.plain)

            Text(habit.title)
                .font(.system(size: 15, weight: fontWeight))
                .foregroundColor(textColor)

            Spacer()

            Menu {
                Button("Add Sub-Habit") {
                    NotificationCenter.default.post(
                        name: .addChildHabit,
                        object: habit
                    )
                }
                Button("Rename") {
                    NotificationCenter.default.post(
                        name: .editHabit,
                        object: habit
                    )
                }
            } label: {
                Image(systemName: "ellipsis")
                    .opacity(0.6)
            }
        }
        .padding(.leading, indent)
        .contentShape(Rectangle())
        .onTapGesture {
            toggleExpand()
        }
    }
}


//import SwiftUI
//extension Notification.Name {
//    static let addChildHabit = Notification.Name("addChildHabit")
//    static let editHabit = Notification.Name("editHabit")
//}
//
///// Recursive view that renders the habit tree.
//struct HabitTreeView: View {
//
//    let parentID: UUID?
//    @ObservedObject private var store = HabitStore.shared
//
//    var body: some View {
//        ForEach(store.children(of: parentID)) { habit in
//            VStack(alignment: .leading) {
//                HabitRow(habit: habit)
//                HabitTreeView(parentID: habit.id)
//                    .padding(.leading, 16)
//            }
//        }
//    }
//}
//
//struct HabitRow: View {
//    let habit: HabitNode
//
//    var body: some View {
//        HStack {
//            Text(habit.title)
//            Spacer()
//            Menu {
//                Button("Add Sub-Habit") {
//                    NotificationCenter.default.post(
//                        name: .addChildHabit,
//                        object: habit
//                    )
//                }
//                Button("Rename") {
//                    NotificationCenter.default.post(
//                        name: .editHabit,
//                        object: habit
//                    )
//                }
//            } label: {
//                Image(systemName: "ellipsis")
//            }
//        }
//
//    }
//}
