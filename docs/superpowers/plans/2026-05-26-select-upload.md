# Select Upload Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement a UIKit iOS 15+ resource selection and optional Qiniu upload demo component.

**Architecture:** Keep public configuration and result models separate from UIKit picker wrappers. Use `ZWBSelectUploadManager` as the facade and `ZWBQiniuUploadManager` as the upload implementation. Keep third-party dependencies guarded by `canImport` to keep the project buildable before pods are installed.

**Tech Stack:** Swift, UIKit, UniformTypeIdentifiers, AVFoundation, CocoaPods, TZImagePickerController, Qiniu, MBProgressHUD.

---

### Task 1: Core Models

**Files:**
- Create: `ZWB_SelectUpload/SelectUpload/Model/ZWBSelectedResource.swift`
- Create: `ZWB_SelectUpload/SelectUpload/Model/ZWBSelectUploadConfiguration.swift`
- Create: `ZWB_SelectUpload/SelectUpload/Model/ZWBSelectUploadResult.swift`
- Create: `ZWB_SelectUploadTests/SelectUploadModelTests.swift`

- [ ] Write tests for default upload mode, token expiry, and aggregate result state.
- [ ] Run tests or type checks and verify missing symbols fail.
- [ ] Implement models with explicit defaults.
- [ ] Re-run verification.

### Task 2: Picker Wrappers

**Files:**
- Create: `ZWB_SelectUpload/SelectUpload/Picker/ZWBPhotoPicker.swift`
- Create: `ZWB_SelectUpload/SelectUpload/Picker/ZWBDocumentPicker.swift`
- Create: `ZWB_SelectUpload/SelectUpload/Picker/ZWBAudioPicker.swift`

- [ ] Implement photo picker with `TZImagePickerController` when available and unsupported failure otherwise.
- [ ] Implement document picker using `UIDocumentPickerViewController`.
- [ ] Implement audio picker as a document picker constrained to audio types.
- [ ] Keep delegates retained during presentation.

### Task 3: Upload And HUD

**Files:**
- Create: `ZWB_SelectUpload/SelectUpload/Upload/ZWBQiniuUploadManager.swift`
- Create: `ZWB_SelectUpload/SelectUpload/HUD/ZWBHUD.swift`

- [ ] Implement token provider flow.
- [ ] Implement pre-upload expiry refresh.
- [ ] Implement one retry for token-expired failures.
- [ ] Add MBProgressHUD wrapper with no-op fallback.

### Task 4: Facade And Demo UI

**Files:**
- Create: `ZWB_SelectUpload/SelectUpload/ZWBSelectUploadManager.swift`
- Modify: `ZWB_SelectUpload/ViewController.swift`
- Modify: `ZWB_SelectUpload/Info.plist`
- Modify: `ZWB_SelectUpload.xcodeproj/project.pbxproj`
- Create: `Podfile`

- [ ] Implement facade methods for photo, audio, and file.
- [ ] Add upload confirmation alert.
- [ ] Replace empty ViewController with programmatic UIKit home screen.
- [ ] Add privacy descriptions.
- [ ] Lower deployment target to iOS 15.
- [ ] Add Podfile.

### Task 5: Verification

**Files:**
- No new files.

- [ ] Run `xcodebuild -project ZWB_SelectUpload.xcodeproj -scheme ZWB_SelectUpload -destination 'generic/platform=iOS Simulator' build`.
- [ ] If pods are installed, run the workspace build instead.
- [ ] Fix compile errors and re-run.

## Self-Review

- The plan covers the confirmed business requirements from the recent session.
- The first version intentionally omits background upload, breakpoint resume, system music picking, recording, and SDK packaging.
- The code paths are separated into models, pickers, upload, HUD, facade, and demo UI.
