import Foundation
import UniformTypeIdentifiers

enum ZWBUploadMode: Equatable {
    /// 默认模式，只返回选择结果，不执行上传。
    case none
    /// 选择完成后弹窗询问用户是否上传。
    case askUser
    /// 选择完成后自动开始上传。
    case automatic
}

struct ZWBPhotoSelectConfiguration: Equatable {
    /// 是否允许选择图片。
    var allowImage = true
    /// 是否允许选择视频。
    var allowVideo = true
    /// 是否允许选择 GIF 图片。
    var allowGIF = true
    /// 是否允许选择 PNG 图片；部分限制需要选择后再校验。
    var allowPNG = true
    /// 是否允许选择 WebP 图片；部分限制需要选择后再校验。
    var allowWebP = true
    /// 是否允许多选。
    var allowMultipleSelection = true
    /// 最大选择数量。
    var maxSelectionCount = 9
    /// 是否展示拍照入口。
    var showCameraEntry = true
    /// 最大图片大小，单位 MB；为空表示不限制。
    var maxImageSizeMB: Double?
    /// 最大视频大小，单位 MB；为空表示不限制。
    var maxVideoSizeMB: Double?
    /// 最大视频时长，单位秒；为空表示不限制。
    var maxVideoDuration: TimeInterval?
    /// 是否允许选择原图。
    var allowOriginalPhoto = true
}

struct ZWBAudioSelectConfiguration: Equatable {
    /// 本地音频文件允许的扩展名。
    var allowedExtensions = ["mp3", "m4a", "wav", "aac", "caf"]
    /// 是否允许多选音频。
    var allowMultipleSelection = true
    /// 最大音频选择数量。
    var maxSelectionCount = 9
    /// 最大音频大小，单位 MB；为空表示不限制。
    var maxAudioSizeMB: Double?
    /// 最大音频时长，单位秒；为空表示不限制。
    var maxAudioDuration: TimeInterval?

    /// 将扩展名转换为系统文件选择器需要的 UTType。
    var allowedTypes: [UTType] {
        allowedExtensions.compactMap { UTType(filenameExtension: $0) }
    }
}

struct ZWBDocumentSelectConfiguration: Equatable {
    /// 文件选择器允许的系统类型，默认允许所有文件。
    var allowedTypes: [UTType] = [.item]
    /// 是否允许多选文件。
    var allowMultipleSelection = true
    /// 最大文件选择数量。
    var maxSelectionCount = 9
    /// 最大文件大小，单位 MB；为空表示不限制。
    var maxFileSizeMB: Double?
}

struct ZWBHUDConfiguration: Equatable {
    /// 上传过程中是否显示 loading HUD。
    var showUploadProgressHUD = true
    /// 上传全部成功后是否显示成功提示。
    var showUploadSuccessHUD = true
    /// 上传存在失败时是否显示失败提示。
    var showUploadFailureHUD = true
}

/// 七牛 token 提供方，由业务侧负责从服务端获取 token。
typealias ZWBQiniuTokenProvider = (
    _ resource: ZWBSelectedResource,
    _ completion: @escaping (Result<ZWBQiniuToken, Error>) -> Void
) -> Void

struct ZWBQiniuUploadConfiguration {
    /// 七牛上传 token 获取闭包。
    var tokenProvider: ZWBQiniuTokenProvider
    /// token 失效时是否刷新 token 并重试。
    var retryWhenTokenExpired = true
    /// token 过期缓冲时间，单位秒；进入该时间窗口会提前刷新。
    var tokenExpireLeeway: TimeInterval = 60
    /// token 失效后的最大重试次数。
    var maxRetryCount = 1

    init(
        retryWhenTokenExpired: Bool = true,
        tokenExpireLeeway: TimeInterval = 60,
        maxRetryCount: Int = 1,
        tokenProvider: @escaping ZWBQiniuTokenProvider
    ) {
        self.retryWhenTokenExpired = retryWhenTokenExpired
        self.tokenExpireLeeway = tokenExpireLeeway
        self.maxRetryCount = maxRetryCount
        self.tokenProvider = tokenProvider
    }
}

struct ZWBSelectUploadConfiguration {
    /// 选择后的上传模式。
    var uploadMode: ZWBUploadMode = .none
    /// 相册选择配置。
    var photo = ZWBPhotoSelectConfiguration()
    /// 音频选择配置，系统 Music 和本地音频文件共用部分配置。
    var audio = ZWBAudioSelectConfiguration()
    /// 普通文件选择配置。
    var document = ZWBDocumentSelectConfiguration()
    /// 七牛上传配置；为空时不能执行上传。
    var qiniu: ZWBQiniuUploadConfiguration?
    /// HUD 展示配置。
    var hud = ZWBHUDConfiguration()
}
