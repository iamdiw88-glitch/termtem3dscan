import SceneKit
import SwiftUI

struct Model3DPreviewView: View {
    @State var project: ScanProject
    @State private var scene: SCNScene?
    @State private var loadError: String?
    @State private var laserInput: String = ""
    @State private var showingCalibrationSheet = false

    private var usdzURL: URL {
        ScanStorageService.shared.usdzURL(for: project)
    }

    var body: some View {
        VStack(spacing: 0) {
            loaDisclaimerBanner

            ZStack {
                if let scene {
                    SceneView(
                        scene: scene,
                        options: [.allowsCameraControl, .autoenablesDefaultLighting]
                    )
                    .ignoresSafeArea(edges: .bottom)
                } else if let loadError {
                    ContentUnavailableView(
                        "ไม่สามารถเปิดโมเดล 3D ได้",
                        systemImage: "exclamationmark.triangle",
                        description: Text(loadError)
                    )
                } else {
                    ProgressView("กำลังโหลดโมเดล 3D...")
                }

                VStack {
                    Spacer()
                    bottomInfoBar
                }
                .padding()
            }
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    laserInput = project.laserReferenceMeters.map { String(format: "%.3f", $0) } ?? ""
                    showingCalibrationSheet = true
                } label: {
                    Label("ระยะเลเซอร์", systemImage: "ruler")
                }

                if FileManager.default.fileExists(atPath: usdzURL.path) {
                    ShareLink(item: usdzURL) {
                        Label("แชร์ .usdz", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .alert("บันทึกระยะอ้างอิงจากเลเซอร์ (เมตร)", isPresented: $showingCalibrationSheet) {
            TextField("เช่น 4.250", text: $laserInput)
                .keyboardType(.decimalPad)
            Button("บันทึก") {
                if let value = Double(laserInput.replacingOccurrences(of: ",", with: ".")) {
                    project.laserReferenceMeters = value
                    try? ScanStorageService.shared.saveMetadata(project)
                }
            }
            Button("ยกเลิก", role: .cancel) {}
        } message: {
            Text("ใช้ค่าระยะอ้างอิงจาก Leica DISTO / Bosch GLM เพื่อเตรียมสอบเทียบสเกลใน Phase 2")
        }
        .onAppear(perform: loadScene)
    }

    private var loaDisclaimerBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.orange)
            Text("LOA20 (ความคลาดเคลื่อน 1–5 ซม.): ใช้สำหรับอ้างอิงเบื้องต้น กรุณาวัดซ้ำด้วยเลเซอร์/ตลับเมตรก่อนงานโครงสร้างหรือสั่งผลิต")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.1))
    }

    private var bottomInfoBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("ใช้นิ้วหมุน • ถ่างนิ้วเพื่อซูม • 2 นิ้วแพน")
                    .font(.caption.weight(.medium))
                if let ref = project.laserReferenceMeters {
                    Text(String(format: "ระยะเลเซอร์อ้างอิง: %.3f ม.", ref))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func loadScene() {
        do {
            let loaded = try SCNScene(url: usdzURL, options: nil)
            loaded.background.contents = UIColor.systemBackground
            self.scene = loaded
        } catch {
            self.loadError = error.localizedDescription
        }
    }
}
