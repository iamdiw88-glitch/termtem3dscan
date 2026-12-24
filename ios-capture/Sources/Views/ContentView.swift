import SwiftUI

struct ContentView: View {
    @State private var projects: [ScanProject] = []
    @State private var showingScanner = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                loaBanner

                if projects.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(projects) { project in
                            NavigationLink(value: project) {
                                projectRow(project)
                            }
                        }
                        .onDelete(perform: deleteProjects)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("เติมเต็มสแกน 3D")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingScanner = true
                    } label: {
                        Label("สแกนใหม่", systemImage: "camera.viewfinder")
                            .font(.headline)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationDestination(for: ScanProject.self) { project in
                Model3DPreviewView(project: project)
            }
            .fullScreenCover(isPresented: $showingScanner) {
                RoomScanView { newProject in
                    projects.insert(newProject, at: 0)
                }
            }
            .onAppear(perform: reloadProjects)
        }
    }

    private var loaBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text("ความแม่นยำ LiDAR ระดับ LOA20 (1–5 ซม.) — สำหรับอ้างอิงเบื้องต้น ควรสอบเทียบด้วยเครื่องวัดเลเซอร์หน้างาน")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.08))
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("ยังไม่มีไฟล์สแกน 3D", systemImage: "cube.transparent")
        } description: {
            Text("กดปุ่ม \"สแกนใหม่\" ด้านบนขวา เพื่อสแกนห้องด้วย LiDAR และหมุนดูโมเดล 3D ในเครื่องได้ทันที")
        } actions: {
            Button {
                showingScanner = true
            } label: {
                Label("เริ่มสแกนห้องแรก", systemImage: "camera.viewfinder")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func projectRow(_ project: ScanProject) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "cube.fill")
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .frame(width: 36, height: 36)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(project.name)
                    .font(.headline)
                Text(project.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("3D USDZ")
                .font(.caption2.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.secondary.opacity(0.12), in: Capsule())
        }
        .padding(.vertical, 4)
    }

    private func reloadProjects() {
        projects = ScanStorageService.shared.loadProjects()
    }

    private func deleteProjects(at offsets: IndexSet) {
        for index in offsets {
            let project = projects[index]
            try? ScanStorageService.shared.deleteProject(project)
        }
        projects.remove(atOffsets: offsets)
    }
}
