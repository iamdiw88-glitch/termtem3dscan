import RoomPlan
import SwiftUI

struct RoomCaptureViewRepresentable: UIViewRepresentable {
    @ObservedObject var controller: RoomScanController

    func makeUIView(context: Context) -> RoomCaptureView {
        let view = controller.makeCaptureView()
        controller.startSession()
        return view
    }

    func updateUIView(_ uiView: RoomCaptureView, context: Context) {}
}

struct RoomScanView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var controller = RoomScanController()
    @State private var scanName: String = ""
    @State private var showingSavePrompt = false
    @State private var saveError: String?

    let onSaved: (ScanProject) -> Void

    var body: some View {
        ZStack {
            if RoomScanController.isLiDARSupported {
                RoomCaptureViewRepresentable(controller: controller)
                    .ignoresSafeArea()

                VStack {
                    topBar
                    Spacer()
                    bottomControls
                }
                .padding()
            } else {
                unsupportedDeviceView
            }
        }
        .alert("บันทึกงานสแกน 3D", isPresented: $showingSavePrompt) {
            TextField("ตั้งชื่อห้อง / โซน (เช่น ห้องนั่งเล่น)", text: $scanName)
            Button("บันทึก") {
                saveScan()
            }
            Button("ยกเลิก", role: .cancel) {
                dismiss()
            }
        } message: {
            Text("โมเดล .usdz จะถูกบันทึกไว้ในเครื่อง iPad (Offline-first) เพื่อเปิดหมุนดู 3D ได้ทันที")
        }
        .alert("เกิดข้อผิดพลาด", isPresented: Binding(
            get: { saveError != nil || controller.errorMessage != nil },
            set: { if !$0 { saveError = nil; controller.errorMessage = nil } }
        )) {
            Button("ตกลง", role: .cancel) {}
        } message: {
            Text(saveError ?? controller.errorMessage ?? "")
        }
        .onChange(of: controller.hasFinishedScan) { _, finished in
            if finished {
                let formatter = DateFormatter()
                formatter.dateFormat = "dd MMM HH:mm"
                scanName = "Scan \(formatter.string(from: Date()))"
                showingSavePrompt = true
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Label("ปิด", systemImage: "xmark.circle.fill")
                    .font(.headline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
            }

            Spacer()

            Text("LOA20 (1–5 ซม.) • ขยับ iPad ช้าๆ รอบห้อง")
                .font(.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
        }
    }

    private var bottomControls: some View {
        HStack(spacing: 16) {
            if controller.isScanning {
                Button {
                    controller.stopSession()
                } label: {
                    Label("เสร็จสิ้นการสแกน", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(Color.accentColor, in: Capsule())
                        .foregroundStyle(.white)
                }
            } else if controller.isProcessing {
                ProgressView("กำลังสร้างโมเดล 3D...")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: Capsule())
            }
        }
    }

    private var unsupportedDeviceView: some View {
        VStack(spacing: 16) {
            Image(systemName: "lidar.sensor")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("อุปกรณ์นี้ไม่รองรับ LiDAR RoomPlan")
                .font(.title2.bold())
            Text("การสแกน 3D ต้องใช้งานบน iPad Pro หรือ iPhone Pro ที่มีเซ็นเซอร์ LiDAR (iPadOS 17.0 ขึ้นไป)")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Button("กลับหน้าหลัก") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func saveScan() {
        do {
            let tempURL = try controller.exportTempUSDZ()
            let finalName = scanName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "Room Scan"
                : scanName.trimmingCharacters(in: .whitespacesAndNewlines)
            let project = try ScanStorageService.shared.saveNewScan(name: finalName, usdzTempURL: tempURL)
            try? FileManager.default.removeItem(at: tempURL)
            onSaved(project)
            dismiss()
        } catch {
            saveError = error.localizedDescription
        }
    }
}
