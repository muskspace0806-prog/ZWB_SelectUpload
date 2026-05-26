# View Based Entry Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Change the public select/upload entry points from `UIViewController` based APIs to `UIView` based APIs.

**Architecture:** Public facade methods accept the triggering `UIView`. The manager resolves the nearest owning `UIViewController` internally before presenting pickers or alerts. Picker classes continue to present from controllers internally, keeping UIKit presentation rules centralized.

**Tech Stack:** Swift, UIKit, responder chain, CocoaPods workspace build.

---

### Task 1: Public API

**Files:**
- Modify: `ZWB_SelectUpload/SelectUpload/ZWBSelectUploadManager.swift`

- [ ] Replace `selectPhoto(from viewController:)`, `selectAudio(from viewController:)`, and `selectFile(from viewController:)` with `from view: UIView`.
- [ ] Add a helper that resolves a `UIViewController` through the responder chain.
- [ ] Return a clear unsupported error through callbacks when a controller cannot be resolved.

### Task 2: Demo Usage

**Files:**
- Modify: `ZWB_SelectUpload/ViewController.swift`

- [ ] Call the manager with the triggering button/view instead of `self`.
- [ ] Keep Chinese comments updated.

### Task 3: Verification

**Files:**
- No new files.

- [ ] Run `xcodebuild -workspace ZWB_SelectUpload.xcworkspace -scheme ZWB_SelectUpload -destination 'generic/platform=iOS Simulator' build`.
- [ ] Fix compile errors and re-run until successful.

## Self-Review

- The plan removes the public controller dependency as requested.
- Picker internals still use UIViewController because UIKit presentation requires it.
- The demo now reflects real view-triggered usage.
