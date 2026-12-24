# เติมเต็มสแกน — LiDAR-to-SketchUp Hybrid System

ระบบสแกนพื้นที่ด้วย iPad Pro (LiDAR) และแปลงไฟล์อัตโนมัติเข้า SketchUp พร้อมเว็บดูโมเดล 3D โดยพัฒนาจาก Windows + Google Antigravity และคอมไพล์แอป iPadOS ผ่าน GitHub Actions (`macos-26`)

## โครงสร้างโฟลเดอร์

- `GEMINI.md` — กฎ Workspace สำหรับ Google Antigravity (`always_on`)
- `cloud-pipeline/` — ระบบหลังบ้านแปลงไฟล์ 3D ด้วย Blender Headless (`OBJ -> DAE <500k polys`, `OBJ -> GLB`)
- `web-viewer/` — เว็บพอร์ทัลอัปโหลดงาน, ช่องสอบเทียบระยะเลเซอร์, และตัวดูโมเดล 3D (`Three.js` + `PlayCanvas SuperSplat`)
- `ios-capture/` — แอป Native iPadOS (`SwiftUI` + `ARKit` + `RoomPlan` Multi-room + `XcodeGen`)
- `.github/workflows/` — GitHub Actions CI สำหรับบิลด์ `.ipa` (`unsigned_sideload` และ `testflight`)

## ลำดับการพัฒนา

1. **Phase 1 (Windows 100%)**: พัฒนา `cloud-pipeline/` และ `web-viewer/` ให้แปลงและพรีวิวไฟล์ 3D ได้ครบ
2. **Phase 2 (iPadOS + CI)**: พัฒนา `ios-capture/` และรัน `.github/workflows/ios-build.yml` บน `macos-26` เพื่อรับไฟล์ `.ipa`
