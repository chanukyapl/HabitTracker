import CloudKit

/// Handles CloudKit replication.
/// Local storage is always the source of truth.
actor CloudKitSync {

    static let shared = CloudKitSync()

    private let database = CKContainer.default().privateCloudDatabase
    private let recordType = "HabitNode"

    func push(habits: [HabitNode]) async {
        let records = habits.map { habit -> CKRecord in
            let recordID = CKRecord.ID(recordName: habit.id.uuidString)
            let record = CKRecord(recordType: recordType, recordID: recordID)
            record["id"] = habit.id.uuidString
            record["title"] = habit.title
            record["parentID"] = habit.parentID?.uuidString
            record["createdAt"] = habit.createdAt
            record["completedDays"] = habit.completedDays.map { $0 as NSDate }
            record["sortOrder"] = habit.sortOrder
            return record
        }

        let operation = CKModifyRecordsOperation(recordsToSave: records)
        operation.savePolicy = .changedKeys

        do {
            try await database.add(operation)
        } catch {
            print("CloudKit push error:", error)
        }
    }

    func pull() async -> [HabitNode] {
        let query = CKQuery(recordType: recordType, predicate: NSPredicate(value: true))
        do {
            let result = try await database.records(matching: query)
//            return result.matchResults.compactMap { _, value in
//                try? value.get().toHabitNode()
//            }
            return result.matchResults.compactMap { _, value in
                guard let record = try? value.get() else { return nil }
                return record.toHabitNode()
            }

        } catch {
            print("CloudKit pull error:", error)
            return []
        }
    }
}

//extension CKRecord {
//    func toHabitNode() -> HabitNode {
//        HabitNode(
//            id: UUID(uuidString: self["id"] as! String)!,
//            title: self["title"] as! String,
//            parentID: (self["parentID"] as? String).flatMap(UUID.init),
//            createdAt: self["createdAt"] as! Date,
//            completedDays: Set((self["completedDays"] as? [Date]) ?? []),
//            sortOrder: self["sortOrder"] as! Int
//        )
//    }
//}

extension CKRecord {
    func toHabitNode() -> HabitNode? {

        guard
            let idString = self["id"] as? String,
            let id = UUID(uuidString: idString),
            let title = self["title"] as? String,
            let createdAt = self["createdAt"] as? Date,
            let sortOrder = self["sortOrder"] as? Int
        else {
            return nil
        }

        let parentID = (self["parentID"] as? String).flatMap(UUID.init)
        let completed = Set(self["completedDays"] as? [Date] ?? [])

        return HabitNode(
            id: id,
            title: title,
            parentID: parentID,
            createdAt: createdAt,
            completedDays: completed,
            sortOrder: sortOrder
        )
    }
}
