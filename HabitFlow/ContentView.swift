import SwiftUI

struct ContentView: View {

    @ObservedObject private var store = HabitStore.shared
    @StateObject private var uiState = TreeUIState()

    @State private var showAddEditSheet = false
    @State private var addEditMode: AddEditHabitView.Mode?
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                HabitTreeView(
                    parentID: nil,
                    depth: 0,
                    uiState: uiState,
                    searchText: searchText
                )
            }
            .navigationTitle("Habits")
            .searchable(text: $searchText, prompt: "Search habits")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        addEditMode = .add(parent: nil)
                        showAddEditSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .sheet(isPresented: $showAddEditSheet) {
            if let mode = addEditMode {
                AddEditHabitView(mode: mode)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .addChildHabit)) {
            guard let parent = $0.object as? HabitNode else { return }
            uiState.expanded.insert(parent.id)
            addEditMode = .add(parent: parent)
            showAddEditSheet = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .editHabit)) {
            guard let habit = $0.object as? HabitNode else { return }
            addEditMode = .edit(habit: habit)
            showAddEditSheet = true
        }
    }
}


//struct ContentView: View {
//
//    @ObservedObject private var store = HabitStore.shared
//
//    // Sheet control
//    @State private var showAddEditSheet = false
//    @State private var addEditMode: AddEditHabitView.Mode?
//
//    var body: some View {
//        NavigationStack {
//            List {
//                HabitTreeView(parentID: nil)
//            }
//            .navigationTitle("Habits")
//            .toolbar {
//                ToolbarItem(placement: .primaryAction) {
//                    Button {
//                        // Add root habit
//                        addEditMode = .add(parent: nil)
//                        showAddEditSheet = true
//                    } label: {
//                        Image(systemName: "plus")
//                    }
//                }
//            }
//        }
//        .sheet(isPresented: $showAddEditSheet) {
//            if let mode = addEditMode {
//                AddEditHabitView(mode: mode)
//            }
//        }
//        .onReceive(NotificationCenter.default.publisher(for: .addChildHabit)) { notification in
//            guard let parent = notification.object as? HabitNode else { return }
//            addEditMode = .add(parent: parent)
//            showAddEditSheet = true
//        }
//        .onReceive(NotificationCenter.default.publisher(for: .editHabit)) { notification in
//            guard let habit = notification.object as? HabitNode else { return }
//            addEditMode = .edit(habit: habit)
//            showAddEditSheet = true
//        }
//    }
//}
