# Workspace Rules: LiDAR-to-SketchUp Hybrid System

## 1. Architecture & Directory Boundaries
This repository is a hybrid monorepo. Keep modules strictly separated:
- `/ios-capture`: Native iPadOS Swift/SwiftUI app (ARKit + RoomPlan). Compiled on macOS CI (`macos-26`).
- `/cloud-pipeline`: Headless 3D processing & conversion service (runs on Windows/Linux).
- `/web-viewer`: Web portal, job dashboard, and 3D viewer (runs on Windows/Linux).

## 2. iPadOS Tech Stack & Constraints (2026 Standards)
- **Pure Apple Frameworks & SPM Only**: Use `SwiftUI`, `ARKit`, `RoomPlan`, `RealityKit`, `ModelIO`, and Swift Package Manager (SPM). **NEVER** use CocoaPods (`Podfile` / `.xcworkspace` from Pods) as CocoaPods trunk is read-only.
- **SDK & OS Targets**: Minimum deployment target `iPadOS 17.0`. Build against `iPadOS 26 SDK` (`macos-26` runner).
- **Hardware Guard**: Always check `RoomCaptureSession.isSupported` before starting capture. Provide a clear, graceful fallback UI on non-LiDAR iPads/simulators.
- **Multi-Room Scanning**: Use `RoomCaptureSession(arSession:)` combined with `StructureBuilder` to merge multiple rooms into a single unified model.
- **Keyframe Throttling**: Capture ARKit RGB-D + camera pose keyframes at **2–5 fps** max (never 60 fps) to prevent thermal throttling and memory/storage exhaustion.
- **Offline-First**: Save all raw scans (`.usdz`, `.obj`, keyframes, metadata) locally to `FileManager` first, with a resumable background upload queue when Wi-Fi/internet is available.
- **Info.plist & Entitlements**:
  - Must include `NSCameraUsageDescription` and `UIRequiredDeviceCapabilities` (`lidar` / `arkit`).
  - Support optional `com.apple.developer.kernel.increased-memory-limit` entitlement for large multi-room scans (document clearly for signed vs. free-sideload builds).

## 3. 3D Conversion & SketchUp Pipeline
- **Blender Headless Only**: Use Blender in headless/background mode (`blender -b -P script.py`) for automated mesh decimation and format conversion:
  - `OBJ -> DAE` (Collada) strictly decimated to **< 500,000 polygons** for clean SketchUp import without paid plugins.
  - `OBJ -> GLB` for lightweight web preview.
- **Forbidden**: **NEVER** use CloudCompare CLI to convert raw `PLY -> DXF` directly for architectural CAD (produces unusable triangle soup).

## 4. Accuracy & Calibration
- **LOA20 Disclaimer**: Always display a visible accuracy disclaimer in both the iPad app and web viewer stating **LOA20 (1–5 cm tolerance)** — scans are for preliminary/as-built reference and must be verified with laser/tape measurements before structural or fabrication use.
- **Laser Calibration Override**: Include UI/data fields allowing users to input reference lengths from Bluetooth laser distance meters (e.g., Leica DISTO / Bosch GLM) to scale/verify room dimensions.

## 5. Security & Git Hygiene
- **NEVER** commit `.p12`, `.mobileprovision`, `.p8` (App Store Connect API keys), `.env` files, or raw client scan data.
- Keep all signing credentials in GitHub Actions Secrets and exclude sensitive artifacts in `.gitignore`.
