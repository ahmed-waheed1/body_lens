# Body Lens

Body Lens uses **Google ML Kit Pose Detection** (fully on-device) to analyse posture, measure body proportions, and track symmetry. Pick a photo or use the live camera feed, get an instant skeleton overlay with measurements, and track your progress over time.

---

## Features

| Feature | Description |
|---------|-------------|
| **Pose Analysis** | Pick any photo; detect 33 body landmarks with a skeleton overlay |
| **Body Measurements** | Shoulder/hip widths, torso/arm/leg lengths, S/H ratio, joint angles — all normalised |
| **Symmetry Analysis** | Left/right limb comparison and shoulder/hip balance with a 0–100 score |
| **Posture Detection** | Flags shoulder tilt, hip tilt, lateral trunk lean, and head misalignment (mild / moderate severity) |
| **Live Camera** | Real-time skeleton overlay with frame throttling for smooth performance |
| **Progress History** | Every analysis is auto-saved; swipe to delete, tap to revisit |
| **Export** | Capture the annotated image (overlay included) and save to the device gallery |
| **Pinch-to-Zoom** | Pan and zoom the analysis image to inspect fine details |
| **Landmark Tooltip** | Tap any landmark to see its name and confidence score |
| **Overlay Toggle** | Show / hide the skeleton with one tap |
| **Onboarding** | 3-screen welcome carousel shown on first launch |

---

## Screenshots

<table>
  <tr>
    <td align="center">
      <img src="screenshots/01_onboarding.png" width="200" alt="Onboarding"/>
      <br/><sub><b>Onboarding</b></sub>
    </td>
    <td align="center">
      <img src="screenshots/02_home.png" width="200" alt="Home"/>
      <br/><sub><b>Home</b></sub>
    </td>
    <td align="center">
      <img src="screenshots/03_live_detection.png" width="200" alt="Live Detection"/>
      <br/><sub><b>Live Detection</b></sub>
    </td>
    <td align="center">
      <img src="screenshots/04_pose_analysis.png" width="200" alt="Pose Analysis"/>
      <br/><sub><b>Pose Analysis</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="screenshots/05_measurements.png" width="200" alt="Measurements"/>
      <br/><sub><b>Measurements</b></sub>
    </td>
    <td align="center">
      <img src="screenshots/06_history.png" width="200" alt="History"/>
      <br/><sub><b>History</b></sub>
    </td>
    <td align="center">
      <img src="screenshots/07_history_detail.png" width="200" alt="History Detail"/>
      <br/><sub><b>History Detail</b></sub>
    </td>
  </tr>
</table>

---

## Architecture

Body Lens follows **Clean Architecture** with three layers per feature, wired together with **Riverpod** for dependency injection and state management.

### Layer Overview

```mermaid
flowchart TB
    subgraph Presentation["🖼  Presentation"]
        direction LR
        S[Screens & Widgets]
        N[Notifiers]
        P[Riverpod Providers]
    end

    subgraph Domain["⚙️  Domain"]
        direction LR
        UC[Use Cases]
        E[Entities]
        RI[Repository Interfaces]
    end

    subgraph Data["💾  Data"]
        direction LR
        REPO[Repository Impl]
        DS[DataSources]
        EXT["External\nML Kit · Camera · SharedPrefs · Gal"]
    end

    subgraph Core["🔧  Core"]
        direction LR
        RES["Result&lt;T&gt;  ·  Ok / Err"]
        FAIL[Sealed Failures]
    end

    S --> N --> P --> UC
    UC --> RI & E
    RI -. "implemented by" .-> REPO
    REPO --> DS --> EXT
    REPO & DS --> RES & FAIL
```

### Feature Modules

```mermaid
graph TD
    OB["🚀 Onboarding"]
    BG["🖼  Background Image"]
    PD["🦾 Pose Detection"]
    PR["📈 Progress / History"]
    CORE["🔧 Core\nResult · Failures · SharedPrefs"]

    OB -->|"writes 'onboarding_done' flag"| CORE
    BG -->|picks image file| CORE
    PD -->|"auto-saves AnalysisRecord (fire-and-forget)"| PR
    PD --> CORE
    PR -->|reads & writes JSON| CORE
```

### Image Analysis — End-to-End Data Flow

```mermaid
sequenceDiagram
    actor User
    participant Screen as ImageAnalysisScreen
    participant Notifier as ImagePoseNotifier
    participant Detect as DetectPoseUseCase
    participant ML as ML Kit (on-device)
    participant Measure as CalculateMeasurementsUseCase
    participant Symmetry as CalculateSymmetryUseCase
    participant Posture as CalculatePostureUseCase
    participant Save as SaveAnalysisUseCase

    User->>Screen: Pick photo (gallery / camera)
    Screen->>Notifier: analyze(image)
    Notifier->>Detect: call(image)
    Detect->>ML: InputImage → PoseDetector
    ML-->>Detect: 33 landmarks + confidence
    Detect-->>Notifier: Ok(PoseResult)
    par Derived analyses
        Notifier->>Measure: call(poseResult)
        Notifier->>Symmetry: call(poseResult)
        Notifier->>Posture: call(poseResult)
    end
    Measure-->>Notifier: BodyMeasurements
    Symmetry-->>Notifier: SymmetryAnalysis
    Posture-->>Notifier: PostureAnalysis
    Notifier--)Save: fire-and-forget → SharedPreferences
    Notifier-->>Screen: emit new ImagePoseState
    Screen->>User: Skeleton overlay + measurements panel
```

### Domain Entities

```mermaid
classDiagram
    class PoseResult {
        +Map~PoseLandmarkType, LandmarkPoint~ landmarks
        +double imageWidth
        +double imageHeight
        +get(type) LandmarkPoint?
    }
    class LandmarkPoint {
        +double x
        +double y
        +double z
        +double likelihood
        +PoseLandmarkType type
    }
    class BodyMeasurements {
        +double shoulderWidth
        +double hipWidth
        +double shoulderToHipRatio
        +double torsoLength
        +double leftArmLength
        +double rightArmLength
        +double leftLegLength
        +double rightLegLength
        +double? leftKneeAngle
        +double? rightKneeAngle
    }
    class SymmetryAnalysis {
        +double armLengthDiffPct
        +double legLengthDiffPct
        +double shoulderBalance
        +double hipBalance
        +double overallScore
    }
    class PostureAnalysis {
        +List~PostureIssue~ issues
        +double score
        +bool isGood
    }
    class PostureIssue {
        +String name
        +String description
        +IssueSeverity severity
    }
    class AnalysisRecord {
        +String id
        +String imagePath
        +DateTime createdAt
        +BodyMeasurements measurements
        +SymmetryAnalysis? symmetry
        +PostureAnalysis? posture
    }

    PoseResult "1" --> "*" LandmarkPoint
    PoseResult ..> BodyMeasurements : derived by use case
    PoseResult ..> SymmetryAnalysis : derived by use case
    PoseResult ..> PostureAnalysis : derived by use case
    PostureAnalysis "1" --> "*" PostureIssue
    AnalysisRecord --> BodyMeasurements
    AnalysisRecord --> SymmetryAnalysis
    AnalysisRecord --> PostureAnalysis
```

### Riverpod Provider Graph

```mermaid
graph LR
    subgraph core["Core"]
        SP[sharedPreferencesProvider]
    end

    subgraph bg["Background Image"]
        IPD[ImagePickerDataSource] --> IR[ImageRepository]
        IR --> PIU[pickImageUseCase]
        PIU --> IN[imageNotifier]
    end

    subgraph pose["Pose Detection"]
        PDS[PoseDetectorDataSource] --> PREPO[PoseRepository]
        PREPO --> DPU[detectPoseUseCase]
        DPU --> IPN[imagePoseNotifier]
        CMU[calculateMeasurementsUseCase] --> IPN
        CSU[calculateSymmetryUseCase] --> IPN
        CPU[calculatePostureUseCase] --> IPN
    end

    subgraph progress["Progress"]
        SP --> PLDS[ProgressLocalDataSource]
        PLDS --> PREPO2[ProgressRepository]
        PREPO2 --> SAV[saveAnalysisUseCase]
        PREPO2 --> GET[getHistoryUseCase]
        PREPO2 --> DEL[deleteRecordUseCase]
        GET & DEL --> HN[historyNotifier]
    end

    subgraph onboarding["Onboarding"]
        SP --> OBP[onboardingDoneProvider]
    end

    IPN -->|fire-and-forget| SAV
```

---

## Tech Stack

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^2.5.1 | State management & DI |
| `google_mlkit_pose_detection` | ^0.14.1 | On-device pose landmark detection |
| `camera` | ^0.11.0 | Live camera feed & image streaming |
| `image_picker` | ^1.2.2 | Gallery / camera image selection |
| `shared_preferences` | ^2.3.0 | Local history persistence (JSON) |
| `gal` | ^2.3.0 | Save annotated images to device gallery |
| `intl` | ^0.19.0 | Date & time formatting |
| `flutter_native_splash` | ^2.4.7 | Native splash screen |

---

## Getting Started

### Prerequisites

- Flutter SDK `>=3.11.5`
- Android SDK API 21+ or iOS 14+
- A **physical device** (ML Kit pose detection requires a real camera/GPU)

### Setup

```bash
# Clone the repository
git clone https://github.com/ahmed-waheed1/body_lens
cd body_lens

# Fetch dependencies
flutter pub get

# Run on a connected device
flutter run
```

### iOS — extra Info.plist keys

Add these entries to `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Body Lens uses the camera for live pose detection.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Body Lens reads photos for pose analysis.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Body Lens saves annotated images to your photo library.</string>
```

### Android Permissions 

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

---

## Project Structure

```
lib/
├── main.dart                              # Entry point · async SharedPrefs init · OnboardingGate
├── core/
│   ├── errors/failures.dart               # Sealed failure hierarchy
│   ├── result/result.dart                 # Result<T>  Ok / Err
│   └── providers/shared_preferences_provider.dart
│
└── features/
    ├── onboarding/
    │   └── presentation/
    │       ├── providers/onboarding_provider.dart
    │       └── screens/onboarding_screen.dart
    │
    ├── background_image/
    │   ├── domain/
    │   │   ├── repositories/image_repository.dart
    │   │   └── usecases/pick_image_use_case.dart
    │   ├── data/
    │   │   ├── datasources/image_picker_datasource.dart
    │   │   └── repositories/image_repository_impl.dart
    │   └── presentation/
    │       ├── providers/image_providers.dart
    │       ├── notifiers/image_notifier.dart
    │       └── screens/home_screen.dart
    │
    ├── pose_detection/
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── landmark_point.dart
    │   │   │   ├── pose_result.dart
    │   │   │   ├── body_measurements.dart
    │   │   │   ├── symmetry_analysis.dart
    │   │   │   └── posture_analysis.dart
    │   │   ├── repositories/pose_repository.dart
    │   │   └── usecases/
    │   │       ├── detect_pose_use_case.dart
    │   │       ├── calculate_measurements_use_case.dart
    │   │       ├── calculate_symmetry_use_case.dart
    │   │       └── calculate_posture_use_case.dart
    │   ├── data/
    │   │   ├── datasources/pose_detector_datasource.dart
    │   │   └── repositories/pose_repository_impl.dart
    │   └── presentation/
    │       ├── providers/pose_providers.dart
    │       ├── notifiers/
    │       │   ├── image_pose_notifier.dart
    │       │   └── live_pose_notifier.dart
    │       ├── widgets/
    │       │   ├── pose_overlay_painter.dart
    │       │   └── measurements_panel.dart
    │       └── screens/
    │           ├── image_analysis_screen.dart
    │           └── live_camera_screen.dart
    │
    └── progress/
        ├── domain/
        │   ├── entities/analysis_record.dart
        │   ├── repositories/progress_repository.dart
        │   └── usecases/
        │       ├── save_analysis_use_case.dart
        │       ├── get_history_use_case.dart
        │       └── delete_record_use_case.dart
        ├── data/
        │   ├── datasources/progress_local_datasource.dart
        │   └── repositories/progress_repository_impl.dart
        └── presentation/
            ├── providers/progress_providers.dart
            ├── notifiers/history_notifier.dart
            └── screens/
                ├── history_screen.dart
                └── history_detail_screen.dart
```

---
