# Select Upload Design

## Goal

Build a Swift + UIKit iOS 15+ demo component that lets callers choose photos, local audio files, or documents, then optionally upload selected resources to Qiniu.

## Scope

- Home screen with three entries: photo, audio, file.
- Photo selection through `TZImagePickerController/Basic` when available.
- Audio and file selection through `UIDocumentPickerViewController`.
- Optional upload modes: no upload, ask before upload, automatic upload.
- Qiniu upload through a caller-provided token provider.
- Token refresh before expiry and one retry after token-expired upload failure.
- Lightweight `MBProgressHUD` wrapper.

## Out Of Scope

- Background upload.
- Breakpoint resume.
- Complex concurrent upload queues.
- System music library picking.
- Recording audio.
- Packaging as an independent SDK.

## Architecture

The component is organized under `ZWB_SelectUpload/SelectUpload`. Models define stable public configuration and callback types. Picker classes wrap UIKit and third-party selectors. `ZWBSelectUploadManager` coordinates selection, upload confirmation, upload execution, HUD display, and callbacks. `ZWBQiniuUploadManager` handles token acquisition and upload retry behavior.

## Dependencies

The project should use CocoaPods:

```ruby
pod 'TZImagePickerController/Basic'
pod 'Qiniu'
pod 'MBProgressHUD'
```

The code uses `canImport` around pod imports so the app can still compile before pods are installed, with graceful unsupported messages for unavailable integrations.

## Main Flow

```text
User taps entry
  -> Picker returns resources
  -> Manager validates selection
  -> callbacks.onSelectComplete(resources)
  -> uploadMode none: finish
  -> uploadMode askUser: alert asks whether to upload
  -> uploadMode automatic: upload directly
  -> upload manager requests token for each resource
  -> upload starts, reports progress/success/failure
  -> final callbacks.onFinish(result)
```

## Error Handling

- Picker cancel calls `onSelectCancel` and returns a cancelled final result.
- Validation failures return a failed final result.
- Missing Qiniu configuration returns a failed final result when upload is requested.
- Token provider failure fails the related upload.
- Token-expired upload errors trigger one token refresh and retry when configured.

## Verification

- Core model behavior is covered by lightweight XCTest files in `ZWB_SelectUploadTests`.
- App build is verified with `xcodebuild`.
