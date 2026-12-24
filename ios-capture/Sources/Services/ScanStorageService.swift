import Foundation

/// Offline-first storage manager for LiDAR scans under Documents/Scans/<ScanID>/.
/// Phase 2 cloud sync can read directly from these per-scan directories.
final class ScanStorageService {
    static let shared = ScanStorageService()

    private let fileManager = FileManager.default
    private let encoder: JSONEncoder = {
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        return enc
    }()
    private let decoder: JSONDecoder = {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        return dec
    }()

    private init() {}

    var scansRootURL: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("Scans", isDirectory: true)
    }

    func directoryURL(for scanID: UUID) -> URL {
        scansRootURL.appendingPathComponent(scanID.uuidString, isDirectory: true)
    }

    func usdzURL(for project: ScanProject) -> URL {
        directoryURL(for: project.id).appendingPathComponent(project.usdzFileName)
    }

    func loadProjects() -> [ScanProject] {
        ensureRootExists()
        guard let folders = try? fileManager.contentsOfDirectory(
            at: scansRootURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        let projects: [ScanProject] = folders.compactMap { folder in
            let metaURL = folder.appendingPathComponent("metadata.json")
            guard let data = try? Data(contentsOf: metaURL) else { return nil }
            return try? decoder.decode(ScanProject.self, from: data)
        }

        return projects.sorted { $0.createdAt > $1.createdAt }
    }

    @discardableResult
    func saveNewScan(name: String, usdzTempURL: URL) throws -> ScanProject {
        ensureRootExists()
        let project = ScanProject(name: name)
        let folder = directoryURL(for: project.id)
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)

        let destinationUSDZ = usdzURL(for: project)
        if fileManager.fileExists(atPath: destinationUSDZ.path) {
            try fileManager.removeItem(at: destinationUSDZ)
        }
        try fileManager.copyItem(at: usdzTempURL, to: destinationUSDZ)

        try saveMetadata(project)
        return project
    }

    func saveMetadata(_ project: ScanProject) throws {
        let folder = directoryURL(for: project.id)
        if !fileManager.fileExists(atPath: folder.path) {
            try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        let metaURL = folder.appendingPathComponent("metadata.json")
        let data = try encoder.encode(project)
        try data.write(to: metaURL, options: .atomic)
    }

    func deleteProject(_ project: ScanProject) throws {
        let folder = directoryURL(for: project.id)
        if fileManager.fileExists(atPath: folder.path) {
            try fileManager.removeItem(at: folder)
        }
    }

    private func ensureRootExists() {
        if !fileManager.fileExists(atPath: scansRootURL.path) {
            try? fileManager.createDirectory(at: scansRootURL, withIntermediateDirectories: true)
        }
    }
}
