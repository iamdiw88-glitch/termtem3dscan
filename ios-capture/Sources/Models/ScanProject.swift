import Foundation

/// Sync state reserved for Phase 2 cloud-pipeline upload queue.
enum ScanSyncStatus: String, Codable {
    case localOnly
    case queued
    case synced
}

/// Metadata for a single LiDAR room scan stored offline-first on the iPad.
struct ScanProject: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    let createdAt: Date
    let usdzFileName: String
    var roomCount: Int
    /// Optional reference distance from a Bluetooth laser meter (e.g. Leica DISTO / Bosch GLM) for Phase 2 calibration.
    var laserReferenceMeters: Double?
    var syncStatus: ScanSyncStatus

    init(
        id: UUID = UUID(),
        name: String,
        createdAt: Date = Date(),
        usdzFileName: String = "room.usdz",
        roomCount: Int = 1,
        laserReferenceMeters: Double? = nil,
        syncStatus: ScanSyncStatus = .localOnly
    ) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.usdzFileName = usdzFileName
        self.roomCount = roomCount
        self.laserReferenceMeters = laserReferenceMeters
        self.syncStatus = syncStatus
    }
}
