# PlantVision AI

An offline-first Flutter Android application for plant leaf disease screening and guidance, powered by a custom-trained 38-class TensorFlow Lite model and a locally bundled plant pathology knowledge base, with an optional Serverpod Cloud backend.

> **Demo Video:** _Coming soon — replace with your recorded hackathon/demo video link._

---

## Problem Statement

Farmers, gardeners, and growers often lack reliable internet connectivity in the field when inspecting symptomatic crop leaves. Many plant-disease apps fail completely offline or send every photo to a cloud API before showing any guidance. PlantVision AI performs its primary leaf classification, report generation, and scan history storage **entirely on the Android device**.

---

## Core Features

- **100% Offline Primary Workflow:** Capture from camera or pick from gallery → run on-device TFLite inference → generate a structured offline disease report → persist photo and report locally. No internet connection, sign-in, or Serverpod backend is required for diagnosis.
- **Custom 38-Class On-Device Model:** Fine-tuned `MobileNetV3-Small` exported to FP16 TensorFlow Lite (`3.003 MB`) covering 14 PlantVillage crops.
- **Offline Disease Knowledge Base:** 38 locally bundled entries (`assets/ml/plant_disease_knowledge.json`) covering healthy and diseased classes with overview, symptoms, causes, pathogen context, favorable conditions, spread, management, prevention, monitoring, expert-escalation guidance, and source references.
- **Honest Confidence & Ambiguity Handling:** Reports distinguish `confident`, `lowConfidence`, `ambiguous`, and `unavailable` states rather than guessing or fabricating disease severity percentages or chemical dosages.
- **Local Scan History & Dashboard:** Private on-device storage (`scans_index.json` + saved images) drives **Plant Health Overview** counts, **Recent Scans**, and the **Plant Journal** with full report replay and deletion.
- **Consistent Real Crop Photography:** Locally bundled agricultural photographs shared across **Select your crops**, **Crop Library**, and **Home Dashboard → My Crops** (14 ML-supported crops strictly aligned to `assets/ml/labels.txt`).
- **Optional Serverpod Cloud Integration:** Retains Serverpod authentication, cloud history, and optional Gemini analysis endpoints without blocking or slowing down the offline flow.

---

## Screenshots

| Home Dashboard & My Crops | Recent Scans (Offline) | Select Your Crops (14 ML) |
| :---: | :---: | :---: |
| ![Home Dashboard](docs/screenshots/dashboard.jpg) | ![Recent Scans](docs/screenshots/recent_scans.jpg) | ![Select Your Crops](docs/screenshots/select_crops.jpg) |

---

## Architecture

```mermaid
flowchart TD
    A["Camera / Gallery (Android)"] --> B["ImagePreprocessor<br/>[1, 224, 224, 3] FLOAT32 RGB (0–255)"]
    B --> C["TFLite Runtime (On-Device)<br/>plant_classifier.tflite (FP16, 3.003 MB)"]
    C --> D["PlantMLService<br/>Top-3 Ranker & Confidence/Margin Check"]
    D --> E["OfflineDiseaseReportService<br/>plant_disease_knowledge.json (38 entries)"]
    E --> F["Scan Result UI<br/>Structured Offline Report"]
    E --> G["OfflineScanHistoryStore<br/>Private App Docs (JSON + JPEG)"]
    G --> H["Home Dashboard & Plant Journal"]
    C -. "Optional (Online Only)" .-> I["Serverpod Cloud API<br/>(Optional Gemini / Sync)"]
```

### Repository Structure

- `plantvision_ai_flutter/` — Native Flutter Android application (offline ML inference, knowledge base, report UI, local history, real crop photography)
- `plantvision_ai_client/` — Generated Serverpod Dart client
- `plantvision_ai_server/` — Optional Serverpod backend server and migrations
- `.github/workflows/` — CI workflows (`tests.yml`, `analyze.yml`, `format.yml`, `deploy.yml`)

---

## ML Model Details

All values below are verified from [MODEL_LICENSE.md](plantvision_ai_flutter/assets/ml/MODEL_LICENSE.md) and the full `17,579`-image validation export report:

| Property | Value |
| --- | --- |
| Architecture | `mobilenetv3_small_100` (`timm 1.0.32`, ImageNet pretrained, unified 38-class head, `1,556,806` parameters) |
| Training stack | PyTorch `2.5.1+cu121`, CUDA `12.1`, `bfloat16` AMP, NVIDIA RTX 4050 Laptop GPU, Epoch `19` of `20` |
| Export pipeline | PyTorch → ONNX opset 17 (max abs diff `1.19e-07`) → `onnx2tf 1.27.10` SavedModel → TFLite FP16 (`tensorflow-cpu 2.19.1`) |
| Deployed asset | `plantvision_ai_flutter/assets/ml/plant_classifier.tflite` (`3,148,772` bytes / `3.003 MB`, `STORED` uncompressed in APK) |
| SHA-256 | `38FA6FDF9E4CC759202F714313E495EE8FC44D7BE7E2C9F43084B1DBED732C91` |
| Input tensor | `FLOAT32`, NHWC `[1, 224, 224, 3]`, raw RGB `[0.0, 255.0]` (ImageNet normalization embedded inside graph) |
| Output tensor | `FLOAT32`, `[1, 38]` Softmax probabilities (`sum ≈ 1.0`, `max error <= 3.58e-07`) |
| Validation Top-1 Accuracy | **`99.8407%`** (`100.00%` Top-1 agreement with PyTorch) |
| Validation Macro F1 | **`99.8383%`** (`+0.00%` delta vs PyTorch) |
| Top-3 Set Agreement (FP16 vs PyTorch) | **`98.80%`** |

### Dataset & Validation Methodology

- **Source dataset:** 38-class PlantVillage augmented dataset covering 14 crops (`Apple`, `Blueberry`, `Cherry`, `Maize`, `Grape`, `Orange`, `Peach`, `Capsicum & Chilli`, `Potato`, `Raspberry`, `Soybean`, `Squash`, `Strawberry`, `Tomato`), preserving exact index ordering in `assets/ml/labels.txt`.
- **Leak-free leaf-grouped split:** Augmented copies of the same physical leaf were grouped before splitting to prevent train/validation leakage:
  - Training split: **`70,288` images / `36,675` leaf groups**
  - Validation split: **`17,579` images / `9,143` leaf groups**
  - Verified **`0` leaf-group overlap**, **`0` exact SHA-256 overlap**, and **`0` confirmed D4 transformation pixel leaks** between train and validation.

---

## Offline Report Generation

- Powered by `OfflineDiseaseReportService` and `plantvision_ai_flutter/assets/ml/plant_disease_knowledge.json` (`38` entries matching `labels.txt` indices `0..37`).
- Thresholds configured in `PlantMLService`:
  - `confidenceThreshold = 0.45` (below this surfaces `lowConfidence`)
  - `minTopMargin = 0.12` (narrow top-1 / top-2 gap surfaces `ambiguous`)
- Does **not** calculate disease severity percentages from softmax confidence and does **not** invent unverified chemical dosages.

---

## Serverpod Cloud Integration

Optional cloud endpoints (used only when the user invokes optional online features — **offline diagnosis works independently of the cloud backend**):

- **Web / App URL:** https://plantvision-ai.serverpod.space/
- **API Endpoint:** https://plantvision-ai.api.serverpod.space/

`assets/config.json` defaults to `http://localhost:8080` for local development. Release APK builds override this cleanly at compile time via `--dart-define=SERVER_URL=https://plantvision-ai.api.serverpod.space/`.

---

## Development & Build Instructions

### Prerequisites

- **Flutter** `3.50.4` (stable) / **Dart** `3.14.4`
- Android SDK (`minSdk 24`, `targetSdk 36`)

### Local Development (uses `assets/config.json` → `http://localhost:8080`)

```bash
flutter pub get
cd plantvision_ai_flutter
flutter analyze
flutter test
flutter run
```

### Server Tests (optional backend workspace)

```bash
cd plantvision_ai_server
dart test
```

### Production Android APK Build (connects optional cloud features to Serverpod Cloud)

```bash
cd plantvision_ai_flutter
flutter build apk --release --dart-define=SERVER_URL=https://plantvision-ai.api.serverpod.space/
```

Output: `plantvision_ai_flutter/build/app/outputs/flutter-apk/app-release.apk`

> **Signing note:** Local builds fall back to the Android debug signing key (`android/app/build.gradle.kts`) when `SERVERPOD_APP_BUILD` is not set. A dedicated production upload keystore is required before Google Play Store submission.

---

## Android Installation Instructions

1. Enable **Developer options** and **USB debugging** on your Android device (Android 7.0 / API 24+).
2. Install the built APK:

```bash
adb install -r plantvision_ai_flutter/build/app/outputs/flutter-apk/app-release.apk
```

3. Launch **PlantVision AI** (`space.serverpod.plantvision_ai`). You can switch Airplane Mode **ON** and test camera/gallery scanning, offline report generation, and local Journal persistence with zero internet access.

---

## APK Security & SHA-256 Verification

To help users and reviewers verify the integrity of the published Android release APK (`app-release.apk`), the release artifact was scanned on VirusTotal and its SHA-256 checksum is published below.

### VirusTotal Security Scan

| Property | Value |
| --- | --- |
| APK Filename | `app-release.apk` |
| File Size | **84.29 MB** |
| VirusTotal Detection | **0 / 63** |
| SHA-256 | `727a02b998cde108d273f689a09fc3b44ac0fc6b37e7e1abd6a1fba98a36c4b0` |
| VirusTotal Report | [View VirusTotal Analysis](https://www.virustotal.com/gui/file/727a02b998cde108d273f689a09fc3b44ac0fc6b37e7e1abd6a1fba98a36c4b0) |

None of the **63** security vendors listed by VirusTotal flagged the submitted APK as malicious at the time of analysis.

### SHA-256 Integrity Verification

Verifying the SHA-256 checksum confirms that the downloaded `app-release.apk` matches the exact published release file byte for byte and has not been altered or corrupted during download.

**Expected SHA-256 Checksum:**

```text
727a02b998cde108d273f689a09fc3b44ac0fc6b37e7e1abd6a1fba98a36c4b0
```

Run the command for your operating system in the directory containing `app-release.apk` and compare the output against the expected checksum above (case-insensitive):

**Windows PowerShell**

```powershell
Get-FileHash .\app-release.apk -Algorithm SHA256
```

**Windows CMD**

```cmd
certutil -hashfile app-release.apk SHA256
```

**Linux**

```bash
sha256sum app-release.apk
```

**macOS**

```bash
shasum -a 256 app-release.apk
```

### Security Disclaimer

- A matching SHA-256 hash confirms file integrity against the published checksum.
- VirusTotal's **0 / 63** result means no listed security vendor detected the submitted APK as malicious at the time of analysis.
- This does not guarantee absolute security or that the application is completely risk-free.
- VirusTotal results may change over time as security vendors update their detection databases.

---

## Limitations

- Classifies **only 38 trained PlantVillage leaf classes** across 14 crops; it is not a universal plant species identifier.
- Training data consists mainly of controlled lab-background leaf photos; cluttered real-world field backgrounds, extreme lighting, or partial leaves may reduce accuracy.
- Non-leaf images are not guaranteed to be rejected in every case.
- Softmax confidence is **not** diagnostic certainty or disease severity, and recommendations do not replace local agricultural extension / KVK expert diagnosis.

---

## Credits & Licensing References

- **Model provenance & validation details:** [plantvision_ai_flutter/assets/ml/MODEL_LICENSE.md](plantvision_ai_flutter/assets/ml/MODEL_LICENSE.md)
- **Crop photography attributions (Wikimedia Commons):** [plantvision_ai_flutter/assets/images/crops/CREDITS.md](plantvision_ai_flutter/assets/images/crops/CREDITS.md)
- **Offline disease knowledge base:** References are embedded per entry in `plantvision_ai_flutter/assets/ml/plant_disease_knowledge.json` (aligned with public agricultural extension / ICAR / SAU / KVK plant pathology guidance).
- **Framework stack:** Flutter, Riverpod, TensorFlow Lite (`tflite_flutter_gdx_plus`), and Serverpod.
