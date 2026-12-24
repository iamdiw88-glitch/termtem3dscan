import Foundation
import RoomPlan
import SwiftUI

/// Wraps RoomPlan capture lifecycle and exports the scanned room to a temporary USDZ file.
/// Designed so Phase 2 can attach StructureBuilder (multi-room) and ARSession 2-5 fps keyframe logging here.
@MainActor
final class RoomScanController: NSObject, ObservableObject, RoomCaptureViewDelegate, RoomCaptureSessionDelegate {
    @Published var isScanning = false
    @Published var isProcessing = false
    @Published var hasFinishedScan = false
    @Published var errorMessage: String?

    private var captureView: RoomCaptureView?
    private var finalResult: CapturedRoom?

    override init() {
        super.init()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    nonisolated func encode(with coder: NSCoder) {}

    static var isLiDARSupported: Bool {
        RoomCaptureSession.isSupported
    }

    func makeCaptureView() -> RoomCaptureView {
        let view = RoomCaptureView(frame: .zero)
        view.captureSession.delegate = self
        view.delegate = self
        self.captureView = view
        return view
    }

    func startSession() {
        errorMessage = nil
        hasFinishedScan = false
        finalResult = nil
        let config = RoomCaptureSession.Configuration()
        captureView?.captureSession.run(configuration: config)
        isScanning = true
    }

    func stopSession() {
        isScanning = false
        isProcessing = true
        captureView?.captureSession.stop()
    }

    func exportTempUSDZ() throws -> URL {
        guard let result = finalResult else {
            throw NSError(
                domain: "AutoHousePlanner",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "ยังไม่มีข้อมูลสแกนสำหรับบันทึก"]
            )
        }
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("scan-\(UUID().uuidString).usdz")
        if FileManager.default.fileExists(atPath: tempURL.path) {
            try FileManager.removeItem(at: tempURL)
        }
        try result.export(to: tempURL, exportOptions: .parametric)
        return tempURL
    }

    // MARK: - RoomCaptureViewDelegate

    nonisolated func captureView(shouldPresent roomDataForProcessing: CapturedRoomData, error: Error?) -> Bool {
        return error == nil
    }

    nonisolated func captureView(didPresent processedResult: CapturedRoom, error: Error?) {
        Task { @MainActor in
            self.isProcessing = false
            if let error {
                self.errorMessage = error.localizedDescription
                return
            }
            self.finalResult = processedResult
            self.hasFinishedScan = true
        }
    }

    // MARK: - RoomCaptureSessionDelegate

    nonisolated func captureSession(_ session: RoomCaptureSession, didEndWith data: CapturedRoomData, error: Error?) {
        if let error {
            Task { @MainActor in
                self.isScanning = false
                self.isProcessing = false
                self.errorMessage = error.localizedDescription
            }
        }
    }
}
