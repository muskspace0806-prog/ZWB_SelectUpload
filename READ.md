# ZWB_SelectUpload

`ZWB_SelectUpload` 是一个基于 Swift + UIKit 的资源选择与可选上传示例工程，最低兼容 iOS 15。

## 当前状态

- 暂不接入 CocoaPods。
- 暂不接入 Swift Package Manager。
- 源码中保留了 `canImport` 判断，后续接入三方库后可以启用相册选择、七牛上传和 HUD 能力。
- 当前工程优先保证 `.xcodeproj` 可直接打开和编译。

## 功能范围

- 首页包含三个入口：相册、音频、文件。
- 对外入口统一使用 `UIView` 触发，不要求业务层传入 `UIViewController`。
- 内部会通过触发视图的响应链查找最近的控制器来展示选择器。
- 音频入口支持来源选择：系统 Music、本地音频文件。
- 系统 Music 选择结果会保留歌曲标题、艺术家、媒体库持久化 ID 等信息。
- 如果系统 Music 条目没有可上传的本地文件 URL，上传阶段会返回明确错误。
- 上传模块预留七牛 tokenProvider、token 过期刷新、失败后重试一次等能力。

## 目录结构

```text
ZWB_SelectUpload/
  ViewController.swift
  SelectUpload/
    ZWBSelectUploadManager.swift
    Model/
    Picker/
    Upload/
    HUD/
```

## 调用示例

```swift
ZWBSelectUploadManager.selectAudio(
    from: senderButton,
    configuration: ZWBSelectUploadConfiguration(),
    callbacks: ZWBSelectUploadCallbacks(
        onSelectComplete: { resources in
            print("选择完成", resources)
        },
        onFinish: { result in
            print("流程结束", result)
        }
    )
)
```

## 后续接入三方库说明

当前仓库不提交 CocoaPods 或 SPM 配置。后续如果需要启用三方能力，可按项目需要单独接入：

- `TZImagePickerController/Basic`：相册选择。
- `Qiniu`：七牛上传。
- `MBProgressHUD`：HUD 提示。

未接入三方库时，相关代码会通过 `canImport` 走降级逻辑，避免工程无法编译。

## 构建验证

```bash
xcodebuild -project "ZWB_SelectUpload.xcodeproj" -scheme "ZWB_SelectUpload" -destination "generic/platform=iOS Simulator" build
```

## 说明

本项目处于示例封装阶段，暂不作为独立 SDK 发布。
