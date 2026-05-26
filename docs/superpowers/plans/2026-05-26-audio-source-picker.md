# Audio Source Picker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let the audio entry support both system Music library picking and local audio file picking.

**Architecture:** Add a dedicated `ZWBMusicPicker` for `MPMediaPickerController`, keep the existing `ZWBAudioPicker` for `UIDocumentPickerViewController`, and let `ZWBSelectUploadManager.selectAudio` present a source action sheet. Extend `ZWBSelectedResource` with optional Music metadata and protect uploads that have no local URL.

**Tech Stack:** Swift, UIKit, MediaPlayer, UniformTypeIdentifiers, CocoaPods workspace build.

---

### Task 1: Model Support

**Files:**
- Modify: `ZWB_SelectUpload/SelectUpload/Model/ZWBSelectedResource.swift`
- Modify: `ZWB_SelectUpload/SelectUpload/Model/ZWBSelectUploadResult.swift`

- [ ] Add optional `mediaItemTitle`, `mediaItemArtist`, and `mediaItemPersistentID` to selected resources.
- [ ] Add a specific validation error for Music items without a local upload URL.

### Task 2: System Music Picker

**Files:**
- Create: `ZWB_SelectUpload/SelectUpload/Picker/ZWBMusicPicker.swift`

- [ ] Implement `MPMediaPickerControllerDelegate`.
- [ ] Convert picked media items to `ZWBSelectedResource`.
- [ ] Preserve `assetURL` when available.

### Task 3: Audio Source Sheet

**Files:**
- Modify: `ZWB_SelectUpload/SelectUpload/ZWBSelectUploadManager.swift`
- Modify: `ZWB_SelectUpload/Info.plist`

- [ ] Present an action sheet with `系统 Music` and `本地音频文件`.
- [ ] Route Music to `ZWBMusicPicker` and local files to `ZWBAudioPicker`.
- [ ] Add `NSAppleMusicUsageDescription`.

### Task 4: Verification

**Files:**
- No new files.

- [ ] Run `xcodebuild -workspace ZWB_SelectUpload.xcworkspace -scheme ZWB_SelectUpload -destination 'generic/platform=iOS Simulator' build`.
- [ ] Fix compile errors and re-run until successful.

## Self-Review

- The plan preserves local audio upload capability while adding system Music selection.
- The plan explicitly handles Music items without `assetURL`.
- The plan avoids adding unrelated upload or UI changes.
